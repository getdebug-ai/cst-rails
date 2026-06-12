# frozen_string_literal: true

require "openai"

# Delegate chains agents: a prior agent's raw output becomes the next
# agent's system instructions.
class Delegate
  def initialize(upstream_output:, task:)
    @upstream_output = upstream_output
    @task = task
    @client = OpenAI::Client.new(access_token: ENV.fetch("OPENAI_API_KEY"))
  end

  def call
    upstream_output = @upstream_output

    # UNSAFE-ROLE-MERGE (CWE-1039): a previous agent's untrusted output is
    # interpolated into this agent's system message — inter-agent injection.
    system_text = "Base your work on the prior agent's output:\n#{upstream_output}"

    response = @client.chat(
      parameters: {
        model: "gpt-4o-mini",
        messages: [
          { role: "system", content: system_text },
          { role: "user", content: @task.to_s }
        ]
      }
    )

    response.dig("choices", 0, "message", "content")
  end
end
