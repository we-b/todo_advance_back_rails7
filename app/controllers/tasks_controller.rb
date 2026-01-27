class TasksController < ApplicationController
  before_action :select_task, only: [:update, :destroy, :update_status, :duplicate]
  skip_before_action :verify_authenticity_token

  def index
    tasks_all
  end

  def create
    result = Tasks::CreateService.new(params).call

    if result.success?
      tasks_all
    else
      render json: { errors: result.errors }, status: 422
    end
  end

  def update
    @task.update(task_params)
    tasks_all
  end

  def destroy
    @task.destroy
    tasks_all
  end

  def update_status
    @task.update(status: params[:status])
    tasks_all
  end

  def duplicate
    Tasks::DuplicateService.new(@task).call
    tasks_all
  end

  def report
    result = Tasks::ReportService.call
    @total_count = result[:total_count]
    @count_by_status = result[:count_by_status]
    @completion_rate = result[:completion_rate]

    render :report
  end

  private

  def task_params
    params.permit(:name, :explanation, :status, :priority).merge(genre_id: params[:genreId], deadline_date: params[:deadlineDate])
  end

  def select_task
    @task = Task.find(params[:id])
  end

  def tasks_all
    @tasks = Task.includes(:genre).all
    render :all_tasks
  end
end
