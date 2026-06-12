# frozen_string_literal: true

# DbTool — lets the assistant look up a user row by id. The `id` value is
# whatever the model placed in the tool-call arguments.
class DbTool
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
    Rails.logger.info("[DbTool] looking up user for assistant")

    # `args['id']` comes from the LLM and is interpolated directly into the
    # SQL text — classic injection through a tool argument.
    rows = ActiveRecord::Base.connection.execute("SELECT * FROM users WHERE id = #{args['id']}") # UNSAFE-TOOL-OUTPUT (CWE-89)

    { rows: rows.to_a }
  end
end
