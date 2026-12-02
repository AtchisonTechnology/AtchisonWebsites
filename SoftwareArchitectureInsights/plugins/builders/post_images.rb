# frozen_string_literal: true

# WEB-41 §5 and §7: post images that don't sink mobile load times.
#
# The hero PNGs in src/images/posts are 0.4-2.7 MB each, and the home page
# showed ten of them at full size, all loading at once. On Lighthouse's
# throttled phone that pushed the main content to 26 s (10 s on an article).
#
# `post_image` renders one of those images:
#   - On Netlify builds (NETLIFY=true: production and deploy previews), the
#     src and srcset go through Netlify Image CDN (/.netlify/images), which
#     resizes the original and serves WebP. The phone downloads a ~50-150 KB
#     file sized to its screen, not the 2 MB original. The originals are
#     untouched, so og:image and email links still use the full PNG.
#   - Local builds (no Image CDN there) use the original file.
#   - width and height come from the PNG/JPEG header, so the browser
#     reserves the box before the image arrives (no layout shift, §7).
#   - eager: true for the one image that can be the page's main content
#     (the featured post on the home page, the hero on an article):
#     loading="eager" fetchpriority="high". Everything else is
#     loading="lazy", so below-the-fold thumbnails wait until they're
#     scrolled to.
class Builders::PostImages < SiteBuilder
  WIDTHS = [400, 800, 1200, 1600].freeze

  def build
    helper :post_image do |file, css_class:, sizes:, eager: false|
      Builders::PostImages.tag(site, file, css_class: css_class, sizes: sizes, eager: eager)
    end
  end

  def self.tag(site, file, css_class:, sizes:, eager:)
    path = "/images/posts/#{file}"
    width, height = dimensions(File.join(site.source, "images", "posts", file.to_s))
    attrs = {
      "src" => cdn? ? cdn_url(path, WIDTHS[1]) : path,
      "srcset" => (cdn? ? WIDTHS.map { |w| "#{cdn_url(path, w)} #{w}w" }.join(", ") : nil),
      "sizes" => (cdn? ? sizes : nil),
      "width" => width,
      "height" => height,
      "alt" => "",
      "class" => css_class,
      "loading" => eager ? "eager" : "lazy",
      "fetchpriority" => eager ? "high" : nil,
      "decoding" => "async"
    }
    html = attrs.filter_map do |name, value|
      next if value.nil?

      %(#{name}="#{ERB::Util.html_escape(value.to_s)}")
    end
    "<img #{html.join(" ")} />".html_safe
  end

  def self.cdn?
    ENV["NETLIFY"] == "true"
  end

  def self.cdn_url(path, width)
    "/.netlify/images?url=#{path}&w=#{width}&fm=webp&q=75"
  end

  # [width, height] from a PNG or JPEG header, or [nil, nil] if unreadable.
  def self.dimensions(file)
    File.open(file, "rb") do |f|
      head = f.read(24)
      return [nil, nil] unless head && head.bytesize >= 24

      if head.start_with?("\x89PNG".b)
        return head[16, 8].unpack("NN")
      elsif head.start_with?("\xFF\xD8".b)
        return jpeg_dimensions(f)
      end
    end
    [nil, nil]
  rescue SystemCallError
    [nil, nil]
  end

  def self.jpeg_dimensions(f)
    f.seek(2)
    loop do
      marker = f.read(2)
      return [nil, nil] unless marker && marker.getbyte(0) == 0xFF

      type = marker.getbyte(1)
      length = f.read(2)&.unpack1("n")
      return [nil, nil] unless length

      if (0xC0..0xCF).cover?(type) && ![0xC4, 0xC8, 0xCC].include?(type)
        data = f.read(5)
        height, width = data[1, 4].unpack("nn")
        return [width, height]
      end
      f.seek(length - 2, IO::SEEK_CUR)
    end
  end
end
