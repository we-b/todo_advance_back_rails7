module Tasks
  # タスク削除サービス
  class DeleteService
    def initialize(task)
      @task = task
    end

    def call
      if @task.destroy
        ServiceResult.success(@task)
      else
        ServiceResult.from_model_errors(@task)
      end
    end
  end
end
