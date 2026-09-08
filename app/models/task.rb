class Task < ApplicationRecord
  belongs_to :genre

  # 優先度の定義: 低(0) / 中(1) / 高(2)
  enum priority: { low: 0, medium: 1, high: 2 }, _prefix: true

  # バリデーション
  validates :priority, presence: true, inclusion: { in: priorities.keys }
end
