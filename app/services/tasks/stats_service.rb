module Tasks
  class StatsService
    COMPLETED_STATUS = 'completed'

    def call
      @count_by_status = Task.group(:status).count
      @total_count = @count_by_status.values.sum

      {
        total_count: @total_count,
        count_by_status: @count_by_status,
        completion_rate: completion_rate
      }
    end

    private

    def completion_rate
      return 0 if @total_count.zero?

      completed_count = @count_by_status[COMPLETED_STATUS] || 0
      (completed_count.to_f / @total_count * 100).round(1)
    end
  end
end
