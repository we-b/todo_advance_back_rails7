class Tasks::CreateService
  def initialize(params)
    @params = params
  end

  def call
    task = Task.new(task_attributes)

    if task.save
      ServiceResult.new(success: true, task: task)
    else
      ServiceResult.new(success: false, task: task, errors: task.errors.full_messages)
    end
  end

  private

  def task_attributes
    {
      name: @params[:name],
      explanation: @params[:explanation],
      status: @params[:status],
      priority: @params[:priority],
      genre_id: @params[:genreId],
      deadline_date: @params[:deadlineDate]
    }.compact
  end
end
