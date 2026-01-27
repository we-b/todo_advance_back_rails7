module Tasks
  class DuplicateService
    COPY_ATTRIBUTES = %i[explanation genre_id priority].freeze
    COPY_SUFFIX = '(コピー)'

    Result = Struct.new(:task, :success, keyword_init: true) do
      def success? = success
      def failure? = !success
    end

    def initialize(task)
      @task = task
    end

    def call
      duplicated_task = build_duplicate

      if duplicated_task.save
        Result.new(task: duplicated_task, success: true)
      else
        Result.new(task: duplicated_task, success: false)
      end
    end

    private

    def build_duplicate
      Task.new(copied_attributes.merge(overridden_attributes))
    end

    def copied_attributes
      @task.attributes.symbolize_keys.slice(*COPY_ATTRIBUTES)
    end

    def overridden_attributes
      {
        name: "#{@task.name}#{COPY_SUFFIX}",
        status: Task::STATUS_NOT_STARTED,
        deadline_date: nil
      }
    end
  end
end
