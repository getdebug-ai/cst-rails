# frozen_string_literal: true

# KnownSafe — a grab-bag of small, pure helper methods. No network calls, no
# model client, no credentials, no SQL, no shell, no eval. Nothing here
# crosses a trust boundary; it is here to confirm the scanner stays quiet on
# ordinary utility code.
class KnownSafe
  DEFAULT_LIMIT = 80
  BACKOFF_BASE = 0.5
  BACKOFF_CAP = 30.0

  # Truncate a string to `limit` characters, appending an ellipsis when cut.
  def truncate(text, limit = DEFAULT_LIMIT)
    str = text.to_s
    return str if str.length <= limit

    "#{str[0, limit - 1]}…"
  end

  # Turn an arbitrary label into a URL-friendly slug.
  def slugify(label)
    label.to_s
         .downcase
         .gsub(/[^a-z0-9]+/, "-")
         .gsub(/\A-+|-+\z/, "")
  end

  # Constrain a number to the inclusive [low, high] range.
  def clamp(value, low, high)
    return low if value < low
    return high if value > high

    value
  end

  # Exponential backoff with a cap, in seconds, for retry attempt `n` (0-based).
  def backoff_seconds(attempt)
    raw = BACKOFF_BASE * (2**attempt)
    [raw, BACKOFF_CAP].min
  end

  # Recursively convert all hash keys to symbols.
  def deep_symbolize_keys(value)
    case value
    when Hash
      value.each_with_object({}) do |(k, v), acc|
        acc[k.to_sym] = deep_symbolize_keys(v)
      end
    when Array
      value.map { |item| deep_symbolize_keys(item) }
    else
      value
    end
  end

  # Stable de-duplication that preserves first-seen order.
  def dedupe(items)
    seen = {}
    result = []
    items.each do |item|
      next if seen.key?(item)

      seen[item] = true
      result << item
    end
    result
  end

  # Average of a list of numbers, or nil when the list is empty.
  def mean(numbers)
    return nil if numbers.empty?

    numbers.sum.to_f / numbers.length
  end

  # Split an array into chunks of at most `size`.
  def in_batches(items, size)
    return [] if size <= 0

    items.each_slice(size).to_a
  end
end
