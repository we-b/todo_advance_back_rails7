class TaskResponder
  def initialize(controller)
    @controller = controller
  end

  # 全タスク一覧をレスポンス
  def respond_with_all_tasks(status: :ok)
    @controller.instance_variable_set(:@tasks, Task.all)
    @controller.render 'tasks/all_tasks', status: status
  end

  # 統計情報をレスポンス
  def respond_with_stats(stats, status: :ok)
    @controller.instance_variable_set(:@stats, stats)
    @controller.render 'tasks/stats', status: status
  end

  # エラーレスポンス
  def respond_with_errors(errors, status: :unprocessable_entity)
    formatted_errors = format_errors(errors)
    @controller.render json: { errors: formatted_errors }, status: status
  end

  # Not Foundレスポンス
  def respond_with_not_found(message = "Task not found")
    @controller.render json: { error: message }, status: :not_found
  end

  # サーバーエラーレスポンス
  def respond_with_server_error(message = "Internal server error")
    @controller.render json: { error: message }, status: :internal_server_error
  end

  private

  # エラーメッセージを整形
  def format_errors(errors)
    case errors
    when ActiveModel::Errors
      errors.full_messages
    when Array
      errors
    when String
      [errors]
    else
      ["An error occurred"]
    end
  end
end
