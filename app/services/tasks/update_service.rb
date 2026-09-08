module Tasks
  # タスク更新サービス
  class UpdateService
    def initialize(task, params)
      @task = task
      @params = params
    end

    def call
      if @task.update(build_attributes)
        ServiceResult.success(@task)
      else
        ServiceResult.from_model_errors(@task)
      end
    end

    private

    # パラメータをモデル属性に変換
    def build_attributes
      {
        name: @params[:name],
        explanation: @params[:explanation],
        status: @params[:status],
        priority: @params[:priority],
        genre_id: @params[:genreId],
        deadline_date: @params[:deadlineDate]
      }.compact  # nil値を除外
    end
  end
end
