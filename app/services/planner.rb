# frozen_string_literal: true

require "openai"

# Planner turns a user-supplied objective into a step-by-step plan
# using an OpenAI chat completion.
class Planner
  def initialize(params)
    @params = params
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    # PROMPT-INJECTION (CWE-77): request input interpolated straight into the
    # system prompt — the user's objective can rewrite the agent's instructions.
    system_prompt = "You are a planning agent. The user's objective: #{@params[:objective]}"

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: system_prompt },
          { role: "user", content: "Produce a numbered plan." }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
