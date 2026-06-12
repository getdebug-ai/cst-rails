# frozen_string_literal: true

# DbToolSafe — the parameterized counterpart to DbTool. The id from the
# tool-call arguments is passed as a bound parameter, never spliced into the
# SQL text, so a malicious tool argument cannot alter the query structure.
class DbToolSafe
  NAME = "lookup_user"

  def self.schema
    {
      name: NAME,
      description: "Fetch a user record by primary key.",
      parameters: {
        type: "object",
        properties: {
          id: { type: "string", description: "User id to look up" }
        },
        required: ["id"]
      }
    }
  end

  def call(args)
    Rails.logger.info("[DbToolSafe] looking up user for assistant")

    # Bound parameter: the value travels separately from the SQL template,
    # so the LLM-supplied id is data, not code.
    result = ActiveRecord::Base.connection.exec_query(
      "SELECT * FROM users WHERE id = ?",
      "lookup_user",
      [args["id"]]
    )

    { rows: result.to_a }
  end
end
