# The `articles` collection is the entire site: every published SAI
# newsletter issue, byte-identical to its old Kit URL (Spec0024).
#
# This builder:
#   1. Validates every article at read time (date-prefixed filename against
#      slug and date, required date, category and series labels) and warns
#      on a non-published `status`.
#   2. Strips a pasted body's leading title block and trailing bio when they
#      match front matter exactly — the file on disk is never touched.
#   3. Drops any article whose `date` is in the future from a production
#      build entirely (not rendered, not listed, not in the feed or
#      sitemap), so copying a file at 🚀 Ready is safe ahead of its Tuesday
#      send. Dev and Netlify deploy previews show future-dated articles —
#      that is where they get reviewed before they ship, same reasoning as
#      `hidden?` in LeeAtchison/AtchisonAcademy's shared_content.rb.
#   4. Generates one page per category, and per series that has a visible
#      article, from `_data/categories.yml`
#      and `_data/series.yml`.
#   5. Validates article `questions:` keys against src/_questions, stamps
#      sitemap values on each question page, and drops a question with no
#      live article from a production build (WEB-11), same rule as series.
#   6. Validates each question's optional `lead_magnet:` and works out the
#      one call to action each question page and each tagged article shows
#      (WEB-18): the link tagged sai-web/referral/<campaign>/cta when the
#      magnet is on another property, untagged and relative when it is on
#      this site. An article shows the first of its questions that has a
#      magnet — one ask per page.
#   7. Rewrites the sai-email/email UTM tags a pasted body and the rendered
#      bio both carry into sai-web/referral, and makes a self-link to this
#      site relative and untagged — one pass, applied to every page's
#      rendered HTML, so body content and the bio partial share one rule
#      instead of two.
#
# See Spec0024 Part 4.
require "uri"
require "date"

class Builders::SaiContent < SiteBuilder
  # Domains that get a sai-web/referral rewrite (Social Media/UTM Standard.md,
  # "Lee's Domains"). This site's own domain is handled separately below —
  # a link to it is internal, not tagged at all.
  LEE_DOMAINS = %w[
    leeatchison.com
    thesoftwareconductor.com
    architectingforscale.com
    tidesoundings.com
    stosa.org
  ].freeze

  SELF_HOST = "softwarearchitectureinsights.com".freeze

  TITLE_BLOCK_RE = /
    \A\s*
    \#\s*(?<h1>[^\n]+)\n
    \s*\n
    \*(?<subtitle>[^\n*]+)\*\n
    \s*\n
    -{3,}\n
    \s*
  /x

  QUESTION_SITEMAP_PRIORITY = 0.8 # same as articles (WEB-14)
  QUESTION_SITEMAP_CHANGEFREQ = "weekly".freeze

  VALID_CHANGEFREQ = %w[always hourly daily weekly monthly yearly never].freeze

  def build
    hook :site, :post_read do |site|
      categories_by_label = site.data.categories.each_with_object({}) { |c, h| h[c["label"]] = c }
      series_by_label      = site.data.series.each_with_object({}) { |s, h| h[s["label"]] = s }
      bio_template          = site.data.bio["template"]

      resources = site.collections["articles"].resources
      questions = site.collections["questions"].resources
      question_keys = questions.map(&:basename_without_ext)

      questions.each do |question|
        validate_question!(question)
        question.data[:lead_magnet_cta] = lead_magnet_cta(question)
      end
      magnets_by_key = questions.to_h { |q| [q.basename_without_ext, q.data[:lead_magnet_cta]] }

      resources.each do |resource|
        validate_slug!(resource)
        validate_date!(resource)
        validate_categories!(resource, categories_by_label)
        validate_series!(resource, series_by_label)
        validate_question_keys!(resource, question_keys)
        warn_on_status(resource)

        strip_title_block!(resource)
        strip_bio!(resource, bio_template)
        resource.data[:bio_html] = render_bio(bio_template, resource.data.slug)
        resource.data[:lead_magnet_cta] = Array(resource.data.questions).filter_map { |key| magnets_by_key[key] }.first
      end

      resources.reject! { |resource| future_dated?(resource) }

      # After the article filter, so "live" means what the build will ship.
      # A question nobody has tagged yet is also held back in production, so
      # an answer can be written and previewed before its articles exist.
      live_keys = resources.flat_map { |r| Array(r.data.questions) }.uniq
      questions.each do |question|
        question.data.sitemap_priority ||= QUESTION_SITEMAP_PRIORITY
        question.data.sitemap_changefreq ||= QUESTION_SITEMAP_CHANGEFREQ
      end
      questions.reject! { |q| hide_unpublished? && !live_keys.include?(q.basename_without_ext) }
    end

    # Runs after generators (category/series pages included) and before
    # rendering, so every page's sitemap_priority/sitemap_changefreq — hand
    # written or generator-assigned — gets checked once, in one place.
    hook :site, :pre_render do |site|
      # No questions yet (or none live): /questions/ is kept out of the
      # sitemap and marked noindex (Bridgetown still writes the file). Navbar
      # and footer hide their link on the same test.
      if site.collections["questions"].resources.empty?
        site.resources.each do |r|
          next unless r.relative_url.to_s == "/questions/"

          r.data.published = false
          r.data.noindex = true
        end
      end

      site.resources.each do |resource|
        validate_sitemap_priority!(resource)
        validate_sitemap_changefreq!(resource)
      end
    end

    generator do
      site.data.categories.each do |category|
        add_resource :categories, "#{category["key"]}.md" do
          layout "category"
          permalink "/categories/#{category["key"]}/"
          title category["label"]
          category_key category["key"]
          description category["description"]
          sitemap_priority 0.6
          sitemap_changefreq "weekly"
          content ""
        end
      end

      # The generator runs after post_read, so the collection has already
      # lost any future-dated article in production. A series with none left
      # gets no page (and no sitemap entry) until its first article is live.
      series_labels = site.collections["articles"].resources.map { |r| r.data.series }.compact.uniq

      site.data.series.each do |series|
        next unless series_labels.include?(series["label"])

        add_resource :series, "#{series["key"]}.md" do
          layout "series"
          permalink "/series/#{series["key"]}/"
          title series["label"]
          series_key series["key"]
          description series["description"]
          sitemap_priority 0.6
          sitemap_changefreq "weekly"
          content ""
        end
      end
    end

    hook :resources, :post_render do |resource|
      next unless resource.output.is_a?(String) && resource.output.include?("<html")

      resource.output = rewrite_web_utm(resource.output)
    end
  end

  private

  # ---------------------------------------------------------------------
  # Validation
  # ---------------------------------------------------------------------

  # Filenames are date-prefixed (`YYYY-MM-DD-<slug>.md`) so the folder sorts
  # by publication date on disk — the date is in front matter too, but a
  # directory listing is where an already-published article actually gets
  # found. The prefix is filing only: it does not change `slug:`, and the
  # permalink is `/posts/:slug/`, so no published URL carries the date.
  FILENAME_RE = /\A(?<date>\d{4}-\d{2}-\d{2})-(?<slug>.+)\z/.freeze

  def validate_slug!(resource)
    basename = resource.basename_without_ext
    match = FILENAME_RE.match(basename)

    unless match
      raise "#{resource.relative_path}: filename #{basename.inspect} is not date-prefixed " \
            "— article files must be named YYYY-MM-DD-<slug>.md, using the " \
            "article's date:"
    end

    unless match[:slug] == resource.data.slug.to_s
      raise "#{resource.relative_path}: slug: #{resource.data.slug.inspect} does not match " \
            "the filename #{basename.inspect} — the article ID, the part of the " \
            "filename after the date prefix, and slug: must always agree"
    end

    file_date = match[:date]
    front_matter_date = article_date(resource).strftime("%Y-%m-%d")
    return if file_date == front_matter_date

    raise "#{resource.relative_path}: the filename's date prefix #{file_date.inspect} does " \
          "not match date: #{front_matter_date.inspect} — rename the file whenever " \
          "the publication date moves"
  end

  def validate_date!(resource)
    # Not resource.data.date: by the time this hook runs, Bridgetown has
    # already defaulted a missing date to the current build time as a side
    # effect of something reading resource.date (the accessor method, which
    # does `data["date"] ||= site.time`) before this hook fires -- so
    # data.date is never actually nil here even when the front matter never
    # set one. model.data_attributes is the original parsed front matter,
    # untouched by that fallback, so it's the only reliable way to detect a
    # genuinely missing date (verified empirically -- see git history for
    # this line if the mechanism ever needs re-diagnosing).
    return if resource.model.data_attributes["date"]

    raise "#{resource.relative_path}: missing required date: — Bridgetown sorts the " \
          "archive on it and the future-date filter depends on it"
  end

  def validate_categories!(resource, categories_by_label)
    Array(resource.data.categories).each do |label|
      next if categories_by_label.key?(label)

      raise "#{resource.relative_path}: categories: #{label.inspect} is not a known " \
            "category — see src/_data/categories.yml for the exact labels"
    end
  end

  def validate_series!(resource, series_by_label)
    return unless resource.data.series
    return if series_by_label.key?(resource.data.series)

    raise "#{resource.relative_path}: series: #{resource.data.series.inspect} is not a " \
          "known series — see src/_data/series.yml for the exact labels"
  end

  # Questions are named by key (the filename), not title: titles are long and
  # get reworded, keys stay put.
  def validate_question_keys!(resource, question_keys)
    Array(resource.data.questions).each do |key|
      next if question_keys.include?(key)

      raise "#{resource.relative_path}: questions: #{key.inspect} is not a known " \
            "question — it must match a file name in src/_questions (without .md)"
    end
  end

  def validate_question!(question)
    attrs = question.model.data_attributes
    %w[title description order].each do |field|
      next unless attrs[field].to_s.strip.empty?

      raise "#{question.relative_path}: missing required #{field}: — the page, the " \
            "meta description and the /questions/ index all read it"
    end
  end

  # ---------------------------------------------------------------------
  # Lead magnet call to action (WEB-18). Optional on a question file:
  #
  #   lead_magnet:
  #     name: "AI Maturity Self-Check"            # required
  #     pitch: "One or two sentences."            # optional
  #     button: "Get the free self-check"         # optional
  #     url: "https://..."                        # required, untagged
  #     campaign: "ai-maturity"                   # required off-site
  #
  # Returns nil when there is no magnet, so the layouts render nothing.
  # ---------------------------------------------------------------------

  LEAD_MAGNET_DEFAULT_BUTTON = "Get it free".freeze
  CAMPAIGN_RE = /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/.freeze

  def lead_magnet_cta(question)
    magnet = question.model.data_attributes["lead_magnet"]
    return nil if magnet.nil?

    where = "#{question.relative_path}: lead_magnet:"
    raise "#{where} must be a map of name, pitch, button, url and campaign" unless magnet.is_a?(Hash)

    %w[name url].each do |field|
      next unless magnet[field].to_s.strip.empty?

      raise "#{where} missing required #{field}: — the call to action can't render without it"
    end

    url = magnet["url"].to_s.strip
    uri = begin
      URI.parse(url)
    rescue URI::InvalidURIError
      raise "#{where} url: #{url.inspect} is not a valid URL"
    end
    raise "#{where} url: #{url.inspect} must be a full https:// URL" unless uri.host

    if uri.query.to_s.include?("utm_")
      raise "#{where} url: #{url.inspect} already carries UTM tags — give it untagged; the site adds them"
    end

    {
      "name" => magnet["name"].to_s.strip,
      "pitch" => magnet["pitch"].to_s.strip,
      "button" => magnet["button"].to_s.strip.then { |b| b.empty? ? LEAD_MAGNET_DEFAULT_BUTTON : b },
      "href" => lead_magnet_href(uri, magnet["campaign"], where),
    }
  end

  # UTM Standard: a link to another property is tagged sai-web/referral,
  # the magnet's campaign, utm_content=cta, in that order. A link to this
  # site is internal navigation: relative, never tagged.
  def lead_magnet_href(uri, campaign, where)
    if uri.host.sub(/\Awww\./, "") == SELF_HOST
      path = uri.path.to_s.empty? ? "/" : uri.path
      return path + (uri.fragment ? "##{uri.fragment}" : "")
    end

    campaign = campaign.to_s.strip
    unless CAMPAIGN_RE.match?(campaign)
      raise "#{where} campaign: #{campaign.inspect} is missing or not lowercase kebab-case " \
            "— an off-site magnet needs it for utm_campaign"
    end

    tags = URI.encode_www_form(
      utm_source: "sai-web", utm_medium: "referral", utm_campaign: campaign, utm_content: "cta"
    )
    tagged = uri.dup
    tagged.query = [uri.query, tags].compact.reject(&:empty?).join("&")
    tagged.to_s
  end

  def validate_sitemap_priority!(resource)
    priority = resource.data.sitemap_priority
    return if priority.nil?
    return if priority.is_a?(Numeric) && (0..1).cover?(priority)

    raise "#{resource.relative_path}: sitemap_priority: #{priority.inspect} is out of " \
          "range — must be between 0 and 1"
  end

  def validate_sitemap_changefreq!(resource)
    changefreq = resource.data.sitemap_changefreq
    return if changefreq.nil?
    return if VALID_CHANGEFREQ.include?(changefreq)

    raise "#{resource.relative_path}: sitemap_changefreq: #{changefreq.inspect} is not " \
          "valid — expected one of #{VALID_CHANGEFREQ.join(", ")}"
  end

  def warn_on_status(resource)
    status = resource.data.status
    return if status.nil? || status == "published"

    Bridgetown.logger.warn "SaiContent:",
      "#{resource.relative_path}: status: #{status} (expected published) — " \
      "check this wasn't copied in by mistake"
  end

  # ---------------------------------------------------------------------
  # Future-date filter (Spec0024 Part 4). Compares in Pacific time
  # (PacificDate, plugins/builders/pacific_date.rb) rather than the build
  # server's UTC date — Spec0027.
  # ---------------------------------------------------------------------

  def future_dated?(resource)
    return false unless article_date(resource).strftime("%Y-%m-%d") > Builders::PacificDate.today

    hide_unpublished?
  end

  def hide_unpublished?
    Bridgetown.env.production? && ENV["CONTEXT"] != "deploy-preview"
  end

  def article_date(resource)
    date = resource.data.date
    date.is_a?(String) ? Date.parse(date) : date.to_date
  end

  # ---------------------------------------------------------------------
  # Body rule 1 — strip a leading H1 / italic subtitle / --- that matches
  # front matter exactly. The layout owns the title block.
  # ---------------------------------------------------------------------

  def strip_title_block!(resource)
    match = TITLE_BLOCK_RE.match(resource.content.to_s)
    return unless match
    return unless match[:h1].strip == resource.data.title.to_s.strip
    return unless resource.data.subtitle && match[:subtitle].strip == resource.data.subtitle.to_s.strip

    resource.content = resource.content.sub(TITLE_BLOCK_RE, "")
  end

  # ---------------------------------------------------------------------
  # Body rule 3 — strip a trailing bio paragraph that starts with the same
  # sentence as the standard bio, preceded by a `---`. If the pattern isn't
  # found, nothing is stripped and the layout still renders its own bio —
  # a visible duplicate rather than a missing one.
  # ---------------------------------------------------------------------

  def strip_bio!(resource, bio_template)
    strip_match = Regexp.escape(resource.site.data.bio["strip_match"].to_s)
    bio_re = /\n-{3,}\n\s*\*?#{strip_match}.*\z/m
    resource.content = resource.content.to_s.sub(bio_re, "\n")
  end

  def render_bio(template, slug)
    markdown_links_to_html(format(template, campaign: slug))
  end

  # The bio template is prose with plain `[text](url)` links and nothing
  # else — no need for a full Markdown pipeline for one paragraph.
  def markdown_links_to_html(text)
    text.gsub(/\[([^\]]+)\]\(([^)]+)\)/) { %(<a href="#{Regexp.last_match(2)}">#{Regexp.last_match(1)}</a>) }
  end

  # ---------------------------------------------------------------------
  # Body rule 2 — output-HTML UTM rewrite, applied to every rendered page
  # (Spec0024 Part 4). Runs on final HTML, so it sees `&amp;`-escaped
  # ampersands and doesn't care about Markdown vs. already-rendered links.
  # ---------------------------------------------------------------------

  def rewrite_web_utm(html)
    # Scoped to <body> only. Applied to the whole page, this rewrite was
    # also mangling <head> tags with an href to this site -- notably
    # <link rel="canonical">, which it stripped down to a relative path
    # the same way it correctly relativizes a self-link in article prose.
    # Canonical (and anything else in <head>) needs to stay exactly as
    # the template rendered it.
    body_start = html.index("<body")
    return html unless body_start

    html[0...body_start] + html[body_start..].gsub(/href="([^"]+)"/) do
      %(href="#{rewrite_href(Regexp.last_match(1))}")
    end
  end

  def rewrite_href(href)
    unescaped = href.gsub("&amp;", "&")
    uri = begin
      URI.parse(unescaped)
    rescue URI::InvalidURIError
      return href
    end
    return href unless uri.host

    if uri.host.sub(/\Awww\./, "") == SELF_HOST
      return (uri.path.to_s.empty? ? "/" : uri.path) + uri.fragment.to_s.then { |f| f.empty? ? "" : "##{f}" }
    end

    return href unless LEE_DOMAINS.include?(uri.host.sub(/\Awww\./, ""))
    return href unless uri.query

    params = URI.decode_www_form(uri.query)
    return href unless params.include?(%w[utm_source sai-email]) && params.include?(%w[utm_medium email])

    params = params.map do |k, v|
      case k
      when "utm_source" then [k, "sai-web"]
      when "utm_medium" then [k, "referral"]
      else [k, v]
      end
    end
    uri.query = URI.encode_www_form(params)
    uri.to_s.gsub("&", "&amp;")
  end
end
