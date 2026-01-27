class Task < ApplicationRecord
  belongs_to :genre

  validates :name, presence: true

  enum priority: { low: 0, medium: 1, high: 2 }

  STATUS_NOT_STARTED = 0
  STATUS_IN_PROGRESS = 1
  STATUS_COMPLETED = 2


  def self.report_statistics
    counts = group(:status).count
    
    {
      total_count: counts.values.sum,
      count_by_status: {
        not_started: counts[STATUS_NOT_STARTED] || 0,
        in_progress: counts[STATUS_IN_PROGRESS] || 0,
        completed: counts[STATUS_COMPLETED] || 0
      }
    }
  end
end
