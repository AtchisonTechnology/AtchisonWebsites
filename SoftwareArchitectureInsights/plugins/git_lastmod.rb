# frozen_string_literal: true

require "open3"

# WEB-41. Sitemap <lastmod> from the page's real last change: the date of the
# last git commit that touched the page's source file, never the build date
# (Bridgetown fills `date` with the build time on any page without one, which
# stamped every URL with the same day).
#
# One `git log` over the whole repo builds a map of file -> newest commit date,
# so the sitemap costs one git call, not one per page. Paths are resolved with
# File.realpath, so a shared course or book reached through the src/_courses
# or src/_books symlink gets the date of its file under shared/.
#
# A missing date is better than a false one (WEB-41 §2). So the map is empty,
# and every page leaves <lastmod> out, when git isn't there, the checkout is
# shallow (every file would carry the one commit's date), or git fails. A file
# with no commit yet also gets no date.
#
# Copies of this file live in LeeAtchison, AtchisonAcademy and
# SoftwareArchitectureInsights. Keep the three the same.
module GitLastmod
  module_function

  # A fresh map on every call, so a dev server never serves stale dates.
  # Call it once per sitemap render and pass it to #date_for.
  def dates(dir)
    root = git(dir, "rev-parse", "--show-toplevel")&.strip
    return {} if root.nil? || root.empty?
    return {} unless git(root, "rev-parse", "--is-shallow-repository")&.strip == "false"

    log = git(root, "log", "--format=@%cs", "--name-only", "--no-renames", "--", ".")
    return {} unless log

    root = File.realpath(root)
    map = {}
    current = nil
    log.each_line do |line|
      line = line.chomp
      if line.start_with?("@")
        current = line[1..]
      elsif !line.empty? && current
        map[File.join(root, line)] ||= current
      end
    end
    map
  end

  # The newest commit date (YYYY-MM-DD) for any of the given files, or nil.
  def date_for(map, *paths)
    paths.flatten.compact.filter_map do |path|
      map[File.realpath(path)]
    rescue SystemCallError
      nil
    end.max
  end

  # A resource's source file as an absolute path, or nil for a generated page.
  def source_path(site, resource)
    path = resource.respond_to?(:path) ? resource.path.to_s : ""
    return nil if path.empty?

    path = File.join(site.source, path) unless path.start_with?("/")
    File.file?(path) ? path : nil
  end

  def git(dir, *args)
    out, status = Open3.capture2("git", "-C", dir.to_s, *args, err: File::NULL)
    status.success? ? out : nil
  rescue SystemCallError
    nil
  end
end
