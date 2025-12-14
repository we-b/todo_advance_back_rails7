class TasksController < ApplicationController
  before_action :select_task, only: [:update, :destroy, :update_status, :duplicate]
  skip_before_action :verify_authenticity_token
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  def index
    tasks_all
  end

  def create
    @result = Task.create(task_params)
    tasks_all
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
    service = Tasks::DuplicateService.new(@task)
    @result = service.call
    @tasks = Task.all
    render :all_tasks, status: :created
  end

  def stats
    service = Tasks::StatsService.new
    @stats = service.call
    render :stats
  end

  private

  def task_params
    params.permit(:name, :explanation, :status, :priority).merge({ genre_id: params[:genreId], deadline_date: params[:deadlineDate] }.compact_blank)
  end

  def select_task
    @task = Task.find(params[:id])
  end

  def tasks_all
    @tasks = Task.all
    render :all_tasks
  end

  def record_not_found
    render json: { error: 'Task not found' }, status: :not_found
  end
end
