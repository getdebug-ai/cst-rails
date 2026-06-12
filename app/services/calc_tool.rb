# frozen_string_literal: true

require "dentaku"

# CalcTool — an agent tool that evaluates an arithmetic expression chosen by
# the model. The expression is validated against an arithmetic-only allowlist
# and then handed to Dentaku, a dedicated math evaluator (not Kernel#eval and
# not a shell), so there is no path to code or command execution.
class CalcTool
  NAME = "calculate"

  # Digits, the four operators, parentheses, decimal point, and spaces only.
  ARITHMETIC = /\A[0-9+\-*\/(). ]+\z/

  def self.schema
    {
      name: NAME,
      description: "Evaluate a basic arithmetic expression.",
      parameters: {
        type: "object",
        properties: {
          expr: { type: "string", description: "Arithmetic expression, e.g. (2 + 3) * 4" }
        },
        required: ["expr"]
      }
    }
  end

  def call(args)
    expr = args["expr"].to_s

    raise "bad" unless expr.match?(ARITHMETIC)

    result = Dentaku::Calculator.new.evaluate(expr)

    { result: result }
  end
end
