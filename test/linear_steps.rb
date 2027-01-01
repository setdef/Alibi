# frozen_string_literal: true

module LinearSteps
  EVENTS = %i[line call c_call b_call].freeze
  LIB = "#{File.expand_path('../lib', __dir__)}/".freeze
  # Twice the input takes about 2.2 times the steps with a log factor, and about 4 times with a quadratic loop.
  LIMIT = 3
  public_constant(:EVENTS, :LIB, :LIMIT)

  def assert_linear_steps(size)
    # The block returns a lambda, so that the steps of building its input aren't counted.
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
