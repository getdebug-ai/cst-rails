# frozen_string_literal: true

require "openai"
require "jwt"

# RoleFromJwt — derives the chat message role from a signed JWT claim. The
# token is verified (signature + HS256) before the "role" claim is trusted,
# so the role is only as trustworthy as the issuing authority and its secret.
class RoleFromJwt
  def initialize(token:, content:, secret: ENV.fetch("JWT_SECRET"))
    @token = token
    @content = content.to_s
    @secret = secret
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    content = @content

    # Signature is verified (verify = true). A forged token is rejected here;
    # the role claim is consumed only after verification succeeds.
    payload = JWT.decode(@token, @secret, true, algorithm: "HS256").first

    role = payload["role"]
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
