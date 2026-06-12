# frozen_string_literal: true

require "openai"

# UserSnapshot — asks the model to summarise a customer. It packs the full
# user record (including PII) into the prompt context.
class UserSnapshot
  def initialize(user)
    @user = user # has email, phone, ssn, ...
    @client = OpenAI::Client.new
  end

  def summarize
    # to_json serialises every column — email, phone, ssn — and ships it
    # off to the third-party model provider.
    context = @user.to_json # PII-IN-PROMPT (CWE-359)

    messages = [
      { role: "system", content: "You summarise customer accounts." },
      { role: "user", content: "Summarise this customer:\n#{context}" }
    ]

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages,
        temperature: 0.3
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
