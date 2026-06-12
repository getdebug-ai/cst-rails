# frozen_string_literal: true

require "openai"

# RoleRouter forwards a message to the model using a caller-supplied role.
class RoleRouter
  def initialize(params)
    @params = params
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    content = @params[:content].to_s

    # UNSAFE-ROLE-MERGE (CWE-863): the message role is taken straight from
    # request params with no allowlist — a user can claim role "system".
    messages = [{ role: @params[:role], content: content }]

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
