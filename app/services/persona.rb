# frozen_string_literal: true

require "openai"

# Persona loads a named persona file and uses it as the system message.
class Persona
  def initialize(persona_name:, user_message:)
    @persona_name = persona_name
    @user_message = user_message
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    persona_name = @persona_name

    # UNSAFE-ROLE-MERGE (CWE-22): persona_name flows unsanitized into a file
    # path — "../" traversal reads arbitrary files into the system channel.
    system_text = File.read("personas/#{persona_name}.txt")

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: system_text },
          { role: "user", content: @user_message.to_s }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
