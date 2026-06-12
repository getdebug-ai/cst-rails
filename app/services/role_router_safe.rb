# frozen_string_literal: true

require "openai"

# RoleRouterSafe — forwards a message under a caller-supplied role, but only
# after the role is checked against a fixed allowlist. A caller can never
# claim "system" or any other privileged role.
class RoleRouterSafe
  ALLOWED_ROLES = %w[user assistant].freeze

  def initialize(params)
    @role = params[:role].to_s
    @content = params[:content].to_s
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    role = @role
    content = @content

    raise "bad role" unless ALLOWED_ROLES.include?(role)

    messages = [{ role: role, content: content }]

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: messages
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
