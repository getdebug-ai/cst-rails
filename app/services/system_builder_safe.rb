# frozen_string_literal: true

require "openai"

# SystemBuilderSafe — the counterpart to SystemBuilder. The system role
# carries fixed operator instructions and the caller's text is delivered in
# its own user message, so user input can never rewrite the system prompt.
class SystemBuilderSafe
  SYSTEM_INSTRUCTION = "You are a careful assistant. Stay factual."

  def initialize(user_text:)
    @user_text = user_text.to_s
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    # The system content is a frozen literal. The untrusted text rides in a
    # separate user message — no interpolation crosses the trust boundary.
    messages = [
      { role: "system", content: SYSTEM_INSTRUCTION },
      { role: "user", content: @user_text }
    ]

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
