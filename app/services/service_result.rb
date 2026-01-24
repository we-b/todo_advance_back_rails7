class ServiceResult
  attr_reader :task, :errors

  def initialize(success:, task: nil, errors: [])
    @success = success
    @task = task
    @errors = errors
  end

  def success?
    @success
  end

  def failure?
    !@success
  end
end
