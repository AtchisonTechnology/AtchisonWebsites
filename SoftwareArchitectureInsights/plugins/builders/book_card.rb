# frozen_string_literal: true

# WEB-50: the Software Conductor book card.
#
# `with_book_card(html, card)` returns an article body with the card placed
# after its 3rd top-level paragraph (never inside a list, code block or
# heading, since only <p> elements at depth 0 count). Articles with five or
# fewer top-level paragraphs get it at the end. One card per call.
#
# The body HTML is scanned as text (no Nokogiri in this bundle), so the
# article markup is passed through byte for byte.
class Builders::BookCard < SiteBuilder
  AFTER_PARAGRAPH = 3
  SHORT_ARTICLE = 5
  VOID = %w[area base br col embed hr img input link meta source track wbr].freeze
  TAG = %r{<(/?)([a-zA-Z][a-zA-Z0-9]*)\b[^>]*?(/?)>}m

  def build
    helper :with_book_card do |html, card|
      Builders::BookCard.place(html.to_s, card.to_s).html_safe
    end
  end

  # Index just past each top-level </p>.
  def self.paragraph_ends(html)
    ends = []
    depth = 0
    html.scan(TAG) do
      closing, name, self_closed = Regexp.last_match.captures
      name = name.downcase
      next if self_closed == "/" || VOID.include?(name)

      if closing == "/"
        depth -= 1 if depth.positive?
        ends << Regexp.last_match.end(0) if depth.zero? && name == "p"
      else
        depth += 1
      end
    end
    ends
  end

  def self.place(html, card)
    ends = paragraph_ends(html)
    return html + card if ends.length <= SHORT_ARTICLE

    at = ends[AFTER_PARAGRAPH - 1]
    html[0, at] + card + html[at..]
  end
end
