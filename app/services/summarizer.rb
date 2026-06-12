# frozen_string_literal: true

require "openai"

# Summarizer condenses arbitrary user text for a given audience.
class Summarizer
  def initialize(audience:, user_text:)
    @audience = audience
    @user_text = user_text
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    audience = @audience
    user_text = @user_text

    # PROMPT-INJECTION (CWE-77): untrusted user_text concatenated into the
    # instruction prompt with no delimiting or escaping.
    prompt = "Summarize the following for #{audience}:\n#{user_text}"

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "user", content: prompt }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
