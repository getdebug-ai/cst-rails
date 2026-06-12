# frozen_string_literal: true

require "openai"

# PlannerSafe — like Planner, but the system prompt is a static string and
# the user's objective is passed as a distinct user turn. Nothing the user
# supplies is interpolated into the instruction layer.
class PlannerSafe
  def initialize(params)
    @objective = params[:objective].to_s
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def system_prompt
    "You are a planning agent."
  end

  def call
    messages = [
      { role: "system", content: system_prompt },
      { role: "user", content: "Objective: #{@objective}\nProduce a numbered plan." }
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
