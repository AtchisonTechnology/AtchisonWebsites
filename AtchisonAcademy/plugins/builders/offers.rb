# Selling pages: sales pages, offer pages, and the helpers their layouts use
# (Spec0031).
#
# A **sales page** is the permanent, public page for a product. It renders
# with `layout: sales` from a data file, `src/_data/sales/<product>.yml`,
# named by the page's `sales_data:` key. A course's sales page is its own
# course page; a non-course product gets a standalone page.
#
# An **offer page** is a special-price copy of a sales page for one campaign:
# one file in the `offers` collection (`src/_offers/`), rendered with
# `layout: offer` from the same data file, overriding only price, Buy link,
# headline, intro, end date and extra sections. Kit has no discount-code
# field, so every special price needs its own page carrying its coupon link.
#
# At `:site, :post_read` this builder validates every offer and fails the
# build with a readable message if one is wrong, marks every offer noindex
# and sitemap-excluded, computes its `offer_state` (`upcoming`/`active`/
# `ended`) from `opens_at` and `redirect_at`, and drops hidden offers. It runs at high priority so it sees
# each product's sales page before `shared_content.rb` drops hidden courses —
# an offer inherits its sales page's hidden state.
require "uri"
require "time"

class Builders::Offers < SiteBuilder
  # Buy-link tracking (Spec0031 §A8). Arrival parameters copied on by
  # frontend/javascript/index.js win over these.
  UTM_SOURCE = "atchisonacademy"
  UTM_MEDIUM = "web"

  REQUIRED_KEYS = %i[product permalink price buy_url].freeze

  def build
    hook :site, :post_read, priority: :high do |site|
      validate_sales_data!(site)
      offers = site.collections["offers"]&.resources || []
      offers.each { |offer| prepare_offer!(site, offer) }

      # Sales and offer pages are full-width. index.css's generic-page rules
      # box every page that isn't homepage/book/course, and those selectors
      # are kept identical to LeeAtchison's copy, so selling pages opt out the
      # way the webinar pages do: with the "course" body class. "selling"
      # scopes this site's own selling-page rules.
      (site.resources.select { |r| r.data.sales_data } + offers).each do |resource|
        resource.data.page_class = [resource.data.page_class, "course", "selling"].compact.uniq.join(" ")
      end
      validate_unique_permalinks!(offers)
      offers.reject! { |offer| hidden_offer?(site, offer) }
    end

    # The product's sales data hash, for a sales page (`sales_data:`) or an
    # offer (`product:`); nil for any other page.
    helper :sales_data_for do |resource|
      sales_for(resource)
    end

    # True when the course's sales data file says `stage: coming_soon`. The
    # course listings use it for the "Coming Soon" label, so the label goes
    # away on its own when the page flips to `stage: open`.
    helper :coming_soon_course? do |resource|
      sales = sales_for(resource)
      !sales.nil? && Builders::Offers.effective_stage(sales) == "coming_soon"
    end

    # Everything a selling-page partial needs, with the offer's overrides
    # already applied, so no partial branches on sales-vs-offer.
    helper :selling_page do |resource|
      SellingPage.new(sales_for(resource), offer?(resource) ? resource : nil)
    end

    # Selling-page copy from a sales data file, as HTML: escaped first, then
    # **bold**, *italic*, and {contact} — a link to the data file's
    # contact_url, labelled contact_label — expanded. Nothing else is
    # interpreted, so copy can't inject markup.
    helper :sales_text do |text, sales|
      html = ERB::Util.html_escape(text.to_s)
        .gsub(/\*\*(.+?)\*\*/, '<strong>\\1</strong>')
        .gsub(/\*(.+?)\*/, '<em>\\1</em>')
      if sales&.contact_url
        link = %(<a href="#{ERB::Util.html_escape(sales.contact_url)}">#{ERB::Util.html_escape(sales.contact_label)}</a>)
        html = html.gsub("{contact}", link)
      end
      html.html_safe
    end

    # A Kit checkout URL with this site's tracking tags appended. Merges into
    # any query string already present (the launch coupon link has one).
    helper :buy_link do |url, content:, campaign: nil|
      self.class.tag_url(url, content: content, campaign: campaign)
    end

    # The URL to send a reader to for a product right now: the named offer if
    # it exists in this build (not hidden) and is active, else the product's
    # sales page. Used by pages that link to "the current price", e.g. the
    # webinar replay page.
    # The named offer's resource if it is in this build (not hidden) and
    # active, else nil. For pages that show an offer's price and Buy button
    # outside the offer page itself, e.g. the webinar page's offer block.
    helper :current_offer do |product, offer_slug|
      offer = site.collections["offers"].resources.find do |r|
        r.data.product == product && r.data.permalink.to_s.end_with?("/#{offer_slug}/")
      end
      offer if offer && offer.data.offer_state == "active"
    end

    helper :current_offer_url do |product, offer_slug|
      offer = site.collections["offers"].resources.find do |r|
        r.data.product == product && r.data.permalink.to_s.end_with?("/#{offer_slug}/")
      end
      if offer && offer.data.offer_state == "active"
        offer.relative_url
      else
        site.data.sales[product].sales_url
      end
    end
  end

  # The stage a build renders. It is the data file's `stage:`, except that a
  # Netlify deploy preview honours `preview_stage: open` (so the open page can
  # be checked while production stays coming soon). Production never reads it.
  def self.effective_stage(sales)
    stage = sales["stage"] || "open"
    if stage == "coming_soon" && ENV["CONTEXT"] == "deploy-preview" && sales["preview_stage"] == "open"
      "open"
    else
      stage
    end
  end

  def self.tag_url(url, content:, campaign: nil)
    uri = URI.parse(url)
    params = URI.decode_www_form(uri.query.to_s)
    tags = [["utm_source", UTM_SOURCE], ["utm_medium", UTM_MEDIUM]]
    tags << ["utm_campaign", campaign] if campaign
    tags << ["utm_content", content]
    uri.query = URI.encode_www_form(params + tags)
    uri.to_s
  end

  private

  def offer?(resource)
    resource.respond_to?(:collection) && resource.collection&.label == "offers"
  end

  def sales_for(resource)
    return nil unless resource

    key = resource.data.sales_data || (offer?(resource) ? resource.data.product : nil)
    key && site.data.sales && site.data.sales[key]
  end

  STAGES = %w[open coming_soon].freeze
  PLACEHOLDER_FORM_IDS = ["", "tbd"].freeze

  # Checks every sales data file's `stage:` (WEB-17). A `coming_soon` product
  # has no price, so it can have no offer (prepare_offer! checks that), and
  # each of its two signup forms (`demo:`, `waitlist:`) needs a Kit form id.
  # While an id is still the placeholder (`TBD`), the page may build in dev and
  # on a Netlify deploy preview, where it shows a marked placeholder, but a
  # production build fails, so the page cannot go live without its forms.
  def validate_sales_data!(site)
    (site.data.sales || {}).each do |key, sales|
      stage = sales["stage"] || "open"
      unless STAGES.include?(stage)
        raise "src/_data/sales/#{key}.yml: stage: #{stage} is not valid — " \
              "expected one of #{STAGES.join(", ")}"
      end
      validate_open_blockers!(key, sales)
      next unless stage == "coming_soon"

      %w[demo waitlist].each do |block|
        form = sales[block]
        unless form
          raise "src/_data/sales/#{key}.yml: stage: coming_soon requires a #{block}: block"
        end

        next unless PLACEHOLDER_FORM_IDS.include?(form["kit_form_id"].to_s.strip.downcase)
        next unless Bridgetown.env.production? && ENV["CONTEXT"] != "deploy-preview"

        raise "src/_data/sales/#{key}.yml: #{block}.kit_form_id is still a placeholder — " \
              "put the real Kit form id in before this page goes live"
      end
    end
  end

  # `open_blockers:` lists things still waiting on Lee's answer (task 2338).
  # While any remain, a production build of an OPEN page fails, so the stage
  # cannot be flipped with a placeholder still in the copy. A coming-soon
  # build and a deploy preview are unaffected.
  def validate_open_blockers!(key, sales)
    blockers = Array(sales["open_blockers"])
    return if blockers.empty?
    return unless Builders::Offers.effective_stage(sales) == "open"
    return unless Bridgetown.env.production? && ENV["CONTEXT"] != "deploy-preview"

    raise "src/_data/sales/#{key}.yml: open_blockers still has #{blockers.size} item(s) — " \
          "resolve each placeholder, then empty the list before the page opens:\n  - #{blockers.join("\n  - ")}"
  end

  def prepare_offer!(site, offer)
    where = offer.relative_path.to_s
    data = offer.data

    missing = REQUIRED_KEYS.reject { |key| data[key] }
    raise "#{where}: offer is missing #{missing.join(", ")}" unless missing.empty?

    # Rule 1: the product names a sales data file.
    sales = site.data.sales && site.data.sales[data.product]
    unless sales
      raise "#{where}: product: #{data.product} has no sales data file — expected " \
            "src/_data/sales/#{data.product}.yml"
    end

    if sales["stage"] == "coming_soon"
      raise "#{where}: product: #{data.product} is stage: coming_soon, which has no price — " \
            "a coming-soon product cannot have an offer page"
    end

    # Rule 2: the permalink is the sales page URL plus exactly one segment.
    sales_url = sales["sales_url"].to_s
    unless data.permalink.to_s.match?(%r{\A#{Regexp.escape(sales_url)}[a-z0-9][a-z0-9-]*/\z})
      raise "#{where}: permalink: #{data.permalink} must be #{sales_url}<offer-slug>/ — " \
            "the product's sales page URL plus one path segment"
    end

    # Rule 4: an offer is a lower price, or it isn't an offer.
    unless data.price.is_a?(Numeric) && data.price < sales["price"]
      raise "#{where}: price: #{data.price} must be a number lower than the standard " \
            "price (#{sales["price"]}) in src/_data/sales/#{data.product}.yml"
    end

    # Rule 6: the page can't go away before the advertised end.
    ends_at = time_or_nil!(where, data, :ends_at)
    redirect_at = time_or_nil!(where, data, :redirect_at) || ends_at
    if ends_at && redirect_at < ends_at
      raise "#{where}: redirect_at (#{redirect_at}) is earlier than ends_at (#{ends_at})"
    end

    # Rule 7 (WEB-45): an offer may open later than its merge. Before
    # `opens_at`, the page sends visitors to the sales page, in the page only
    # (see offer.erb and index.js). No server rule: a forced 302 written now
    # would keep the page closed after it opens, until the next deploy.
    opens_at = time_or_nil!(where, data, :opens_at)
    if opens_at && (ends_at || redirect_at) && opens_at >= (ends_at || redirect_at)
      raise "#{where}: opens_at (#{opens_at}) must be earlier than ends_at and redirect_at"
    end

    data.opens_at = opens_at
    data.redirect_at = redirect_at
    now = Time.now
    data.offer_state =
      if redirect_at && now >= redirect_at then "ended"
      elsif opens_at && now < opens_at then "upcoming"
      else "active"
      end

    # Always unlisted. No opt-out.
    data.noindex = true
    data.sitemap_exclude = true
  end

  # Rule 5.
  def validate_unique_permalinks!(offers)
    offers.group_by { |offer| offer.data.permalink }.each do |permalink, group|
      next if group.length < 2

      raise "#{group.map(&:relative_path).join(", ")}: offers share permalink #{permalink}"
    end
  end

  def time_or_nil!(where, data, key)
    value = data[key]
    return nil if value.nil?
    return value if value.is_a?(Time)

    raise "#{where}: #{key}: #{value.inspect} must be a timestamp with a UTC offset, " \
          "e.g. 2026-11-22T23:59:59-08:00"
  end

  # An offer is hidden when it says so itself, or while its product's sales
  # page is hidden. Same production/deploy-preview rule as everything else.
  def hidden_offer?(site, offer)
    return true if Builders::SharedContent.hidden?(offer)

    sales_page = site.resources.find { |r| r.data.sales_data == offer.data.product }
    sales_page && Builders::SharedContent.hidden?(sales_page)
  end

  # The view model the sales/offer partials render from. `offer` is nil on a
  # sales page.
  class SellingPage
    attr_reader :sales, :offer

    def initialize(sales, offer)
      @sales, @offer = sales, offer
    end

    def offer? = !offer.nil?
    # "open" (the default) or "coming_soon": no price, no Buy button, a free
    # demo and a waiting list instead (WEB-17).
    def stage = Builders::Offers.effective_stage(sales)
    def coming_soon? = stage == "coming_soon"
    # The section list for the stage rendered. An open page may carry its own
    # `open_sections:` (the data file keeps the coming-soon list in `sections:`).
    def sections
      coming_soon? ? sales.sections : (sales.open_sections || sales.sections)
    end
    # Launch sale (task 2338): a `sale:` block ({price, regular_price, ends,
    # coupon, line, line_short}). Never on a coming-soon page, never on an
    # offer, and gone once `ends` has passed. A page built before `ends` also
    # carries the after-sale state as data-after-* attributes, which index.js
    # swaps in once the visitor's clock passes `ends`: the sale ends with no
    # rebuild and nobody awake.
    def sale_ends
      return nil if sales.sale.nil?

      raw = sales.sale["ends"]
      @sale_ends ||= raw.is_a?(Time) ? raw : Time.parse(raw.to_s)
    end
    def sale = (!offer? && !coming_soon? && sales.sale && Time.now < sale_ends) ? sales.sale : nil
    def sale? = !sale.nil?
    # The Buy href once the sale is over, for index.js to swap in.
    def buy_url_after(content) = sale? ? Builders::Offers.tag_url(sales.buy_url, content: content) : nil
    # WEB-55: a sales page's `price_change:` ({at:, price:}) switches its
    # price, and drops the team pack and the pay-yourself note, at `at`.
    # `switched?`: the build is already past `at`, so the page renders the new
    # state outright. `pending?`: the build is before `at`, so the page renders
    # today's state and also carries the new text for index.js to swap in.
    # Offers never switch.
    def change_at
      return nil if offer? || sales.price_change.nil?

      raw = sales.price_change["at"]
      @change_at ||= raw.is_a?(Time) ? raw : Time.parse(raw.to_s)
    end
    def switched? = !change_at.nil? && Time.now >= change_at
    def pending? = !change_at.nil? && !switched?
    def after_price = sales.price_change&.price
    def price
      return offer.data.price if offer?
      return sale.price if sale?

      switched? ? after_price : sales.price
    end
    def standard_price = sales.price
    # The 5-seat pack, only on a sales page and only before the change.
    def team_pack = (offer? || switched?) ? nil : sales.team_pack
    # Pay-yourself note under the price: gone from the change on.
    def price_note = switched? ? nil : sales.price_section&.note
    # The manager message's paragraphs for the current state, and the new ones
    # a pending page swaps in.
    def manager_message = (switched? && sales.manager.message_after) || sales.manager.message
    def manager_message_after = pending? ? sales.manager.message_after : nil
    # The team line under the manager box: gone from the change on.
    def manager_team? = !team_pack.nil? && sales.manager.team_before
    # The FAQ answer for the current state: the team-pack answer only while
    # the pack exists.
    def faq_answer(item) = (item.a_team_pack && team_pack) ? item.a_team_pack : item.a
    # The sales page may carry its own `headline:`, `lede:` and `roi_line:`
    # (WEB-36). Offers never read them: an offer's hero is its own `headline`
    # or the product's `hook`, with its `intro` in the pitch's place. The home
    # page's featured course reads `hook` and `pitch` directly.
    def headline
      return offer.data.headline || sales.hook if offer?

      sales.headline || sales.hook
    end
    def pitch = (!offer? && sales.lede) || sales.pitch
    def roi_line
      return nil if offer?

      (switched? && sales.roi_line_after) || sales.roi_line
    end
    # The $99 hero line a pending page swaps in (WEB-55).
    def roi_line_after = (pending? && !offer?) ? sales.roi_line_after : nil
    # The payback line under the manager box, for the current state, and the
    # new one a pending page swaps in.
    def manager_after = (switched? && sales.manager.after_switched) || sales.manager.after
    def manager_after_switched = pending? ? sales.manager.after_switched : nil
    # An offer's short paragraph under the headline; nil on a sales page.
    def intro = offer? ? offer.data.intro : nil
    def buy_label = (offer? && offer.data.buy_label) || sales.buy_label
    def campaign = offer? ? offer.data.utm_campaign : nil
    def offer_body? = offer? && !offer.content.to_s.strip.empty?
    def extra_sections = (offer? && offer.data.extra_sections) || []

    def buy_url(content)
      base = offer? ? offer.data.buy_url : sales.buy_url
      base = with_promo(base, sale.coupon) if sale?
      Builders::Offers.tag_url(base, content: content, campaign: campaign)
    end

    def fathom_event
      return sales.fathom_event unless offer?

      "#{sales.fathom_event}-#{offer.data.permalink.to_s.split("/").last}"
    end

    def money(amount) = "$#{amount}"

    # The Buy URL with the sale's coupon (?promo=CODE), keeping any query.
    def with_promo(url, coupon)
      uri = URI.parse(url)
      uri.query = URI.encode_www_form(URI.decode_www_form(uri.query.to_s) + [["promo", coupon]])
      uri.to_s
    end

    # "Ends Sunday, November 22 at midnight Pacific", or nil when the offer
    # has no advertised end or doesn't show it. An offer's `end_line:`
    # replaces the generated wording.
    def end_line
      return nil unless offer? && offer.data.show_end && offer.data.ends_at
      return offer.data.end_line if offer.data.end_line

      t = offer.data.ends_at
      clock = t.hour == 23 && t.min == 59 ? "midnight" : t.strftime("%-l:%M%P")
      # -07:00 is read as Pacific daylight time; set end_line: for anything else.
      zone = { -8 => "Pacific", -7 => "Pacific" }.fetch(t.utc_offset / 3600, t.strftime("UTC%:z"))
      "Ends #{t.strftime("%A, %B %-d")} at #{clock} #{zone}"
    end

    def trailer_id = sales.trailer&.vimeo_id
  end
end
