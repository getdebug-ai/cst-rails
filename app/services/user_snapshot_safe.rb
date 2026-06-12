# frozen_string_literal: true

require "openai"

# UserSnapshotSafe — the privacy-preserving counterpart to UserSnapshot.
# Only a small, explicitly chosen projection of the user record is serialised
# into the prompt. Sensitive columns (email, phone, ssn) are never included.
class UserSnapshotSafe
  def initialize(user)
    @user = user
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def summarize
    user = @user

    # Hand-picked, non-sensitive fields only. The full record never reaches
    # the third-party provider.
    context = { name: user.name, tier: user.tier }.to_json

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
