# frozen_string_literal: true

# Asserts that the work some code does grows in step with its input, by counting the steps Alibi's own code takes (each
# line it runs, and each method or block it calls) instead of the seconds they take, which a slow or shared machine
# changes. Twice the input takes about twice the steps when the work is linear, a little over when it has a log factor,
# and four times when it is quadratic. Steps in the standard library and in gems aren't counted, so the count stays
# small enough for a quadratic loop to stand out from the linear work around it.
module LinearSteps
  EVENTS = %i[line call c_call b_call].freeze
  LIB = "#{File.expand_path('../lib', __dir__)}/".freeze
  # Twice the input may take under this many times the steps. A log factor costs about 2.2 at the sizes the tests use,
  # and a quadratic loop about 4.
  LIMIT = 3
  public_constant(:EVENTS, :LIB, :LIMIT)

  # Runs the lambda the block returns for +size+ and for twice +size+, counts the steps of each, and fails unless
  # twice the input took under LIMIT times the steps. The block builds its input outside the lambda, so the count is of
  # the work alone. Returns what the lambda gave for twice +size+.
  def assert_linear_steps(size)
    few, = steps(yield(size))
    many, result = steps(yield(size * 2))

    assert_operator(many, :<, few * LIMIT, "#{size * 2} took #{many} steps, and #{size} took #{few}: not linear")
    result
  end

  private def steps(work)
    count = 0
    result = nil
    trace = TracePoint.new(*EVENTS) { |event| count += 1 if event.path.start_with?(LIB) }
    trace.enable { result = work.call }
    [count, result]
  end
end
