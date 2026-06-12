# frozen_string_literal: true

require "openai"

# LiveStream — streams a chat completion token-by-token into a sink. The
# client is built with no request_timeout, so a stalled upstream stream can
# hang the calling thread indefinitely.
class LiveStream
  def initialize(sink)
    @sink = sink
    # No request_timeout configured — no upper bound on how long a stream
    # may block.
    @client = OpenAI::Client.new # UNBOUNDED-STREAM (CWE-400)
  end

  def run(msgs)
    stream_proc = proc do |chunk, _bytesize|
      delta = chunk.dig("choices", 0, "delta", "content")
      @sink << delta if delta
    end

    # Streaming call with no timeout and no abort/cancel path: the proc is
    # invoked for every chunk until the provider closes the connection.
    @client.chat(parameters: { model: "gpt-4o-mini", messages: msgs, stream: stream_proc }) # UNBOUNDED-STREAM (CWE-400)
  end
end
