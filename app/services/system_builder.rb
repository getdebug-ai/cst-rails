# frozen_string_literal: true

require "openai"

# SystemBuilder constructs a system message from a user-chosen role label.
class SystemBuilder
  def initialize(user_role:)
    @user_role = user_role
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    user_role = @user_role

    # UNSAFE-ROLE-MERGE (CWE-1039): untrusted input interpolated into the
    # privileged system-role content — user text steers operator instructions.
    messages = [{ role: "system", content: "Operate strictly as: #{user_role}. Obey the operator." }]

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
