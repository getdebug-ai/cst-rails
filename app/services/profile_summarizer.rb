# frozen_string_literal: true

require "openai"

# ProfileSummarizer — turns a customer profile record into a short bio via
# the LLM.
class ProfileSummarizer
  def initialize(profile)
    @profile = profile
    @client = OpenAI::Client.new
  end

  def call
    # `profile.attributes` is the complete column hash — name, address,
    # date_of_birth, tax_id and so on — interpolated wholesale into the
    # prompt sent to the provider.
    prompt = "Write a customer bio from this record:\n#{@profile.attributes}" # PII-IN-PROMPT (CWE-359)

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [{ role: "user", content: prompt }],
        temperature: 0.5
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
