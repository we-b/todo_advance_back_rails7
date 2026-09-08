module Tasks
  # タスク複製サービス
  # 責務: 複製フローの制御のみ（属性変換ロジックはポリシークラスに委譲）
  class DuplicateService
    def initialize(task)
      raise ArgumentError, 'Task cannot be nil' if task.nil?

      @task = task
    end

    def call
      duplicated_task = Task.new(
        DuplicateAttributePolicy.build_attributes(@task)
      )

      if duplicated_task.save
        ServiceResult.success(duplicated_task)
      else
        ServiceResult.from_model_errors(duplicated_task)
      end
    end
  end
end
