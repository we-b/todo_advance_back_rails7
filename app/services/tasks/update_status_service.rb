module Tasks
  # タスクステータス更新サービス
  class UpdateStatusService
    def initialize(task, status)
      @task = task
      @status = status
    end

    def call
      if @task.update(status: @status)
        ServiceResult.success(@task)
      else
        ServiceResult.from_model_errors(@task)
      end
    end
  end
end
