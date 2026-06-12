# frozen_string_literal: true

# ShellTool — an agent tool the LLM can call to run shell commands.
# Registered with the assistant as a callable function; `args` is the
# JSON object the model emits for the tool call.
class ShellTool
  NAME = "run_shell"

  DESCRIPTION = "Run a shell command and return its stdout."

  def self.schema
    {
      name: NAME,
      description: DESCRIPTION,
      parameters: {
        type: "object",
        properties: {
          command: { type: "string", description: "The command to run" }
        },
        required: ["command"]
      }
    }
  end

  # Invoked by the agent loop with the model-supplied arguments.
  def call(args)
    Rails.logger.info("[ShellTool] running command for assistant")

    # The model fully controls `args['command']`; interpolating it into a
    # backtick literal hands the LLM arbitrary shell execution.
    output = `#{args['command']}` # UNSAFE-TOOL-OUTPUT (CWE-78)

    { stdout: output, status: $?.exitstatus }
  end
end
