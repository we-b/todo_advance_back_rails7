module Tasks
  class ReportService
    def self.call
      new.call
    end

    def call
      statistics = Task.report_statistics

      {
        total_count: statistics[:total_count],
        count_by_status: statistics[:count_by_status],
        completion_rate: calculate_completion_rate(statistics)
      }
    end

    private

    def calculate_completion_rate(statistics)
      total = statistics[:total_count]
      completed = statistics[:count_by_status][:completed]

      total.zero? ? 0.0 : (completed.to_f / total * 100).round(1)
    end
  end
end
