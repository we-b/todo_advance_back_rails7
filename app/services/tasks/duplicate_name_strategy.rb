module Tasks
  # タスク複製時の名前変換戦略
  class DuplicateNameStrategy
    def self.generate(original_name)
      "#{original_name}（コピー）"
    end
  end
end
