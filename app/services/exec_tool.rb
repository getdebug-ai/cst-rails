# frozen_string_literal: true

# ExecTool — agent-callable tool that executes a command string the model
# chooses. The arguments hash arrives straight from the LLM tool call.
class ExecTool
  NAME = "exec"

  def self.schema
    {
      name: NAME,
      description: "Execute a command and return the exit status.",
      parameters: {
        type: "object",
        properties: {
          cmd: { type: "string", description: "Command line to execute" }
        },
        required: ["cmd"]
      }
    }
  end

  def call(args)
    Rails.logger.info("[ExecTool] dispatching exec for assistant")

    # `args['cmd']` is attacker-influenceable LLM output. Passing it to
    # `sh -c` runs it through a shell, so any metacharacters execute.
    result = system("sh", "-c", args['cmd']) # UNSAFE-TOOL-OUTPUT (CWE-78)

    { ok: result, status: $?.exitstatus }
  end
end
