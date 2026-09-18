class TasksController < ApplicationController
  before_action :set_responder
  before_action :select_task, only: [:update, :destroy, :update_status, :duplicate]
  skip_before_action :verify_authenticity_token

  # エラーハンドリング
  rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :handle_invalid_record

  def index
    @responder.respond_with_all_tasks
  end

  def create
    result = Tasks::CreateService.new(params).call

    if result.success?
      @responder.respond_with_all_tasks(status: :created)
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  def update
    result = Tasks::UpdateService.new(@task, params).call

    if result.success?
      @responder.respond_with_all_tasks
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  def destroy
    result = Tasks::DeleteService.new(@task).call

    if result.success?
      @responder.respond_with_all_tasks
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  def update_status
    result = Tasks::UpdateStatusService.new(@task, params[:status]).call

    if result.success?
      @responder.respond_with_all_tasks
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  def duplicate
    result = Tasks::DuplicateService.new(@task).call

    if result.success?
      @responder.respond_with_all_tasks(status: :created)
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  def stats
    result = Tasks::StatsService.new.call

    if result.success?
      @responder.respond_with_stats(result.data)
    else
      @responder.respond_with_errors(result.errors)
    end
  end

  private

  # Responderインスタンスを初期化
  def set_responder
    @responder = TaskResponder.new(self)
  end

  # タスクを取得
  def select_task
    @task = Task.find(params[:id])
  end

  # エラーハンドリング: Not Found
  def handle_not_found
    @responder.respond_with_not_found
  end

  # エラーハンドリング: Invalid Record
  def handle_invalid_record(exception)
    @responder.respond_with_errors(exception.record.errors)
  end
end
