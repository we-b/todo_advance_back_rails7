FactoryBot.define do
  factory :task do
    sequence(:name) { |n| "タスク#{n}" }
    explanation { "説明文" }
    deadline_date { Date.today + 7.days }
    status { 0 }
    priority { :medium }  # デフォルトは中優先度
    association :genre

    # 低優先度タスク
    trait :low_priority do
      priority { :low }
    end

    # 高優先度タスク
    trait :high_priority do
      priority { :high }
    end
  end
end
