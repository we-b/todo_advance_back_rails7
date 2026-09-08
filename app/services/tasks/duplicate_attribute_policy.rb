module Tasks
  # タスク複製時の属性コピーポリシー
  class DuplicateAttributePolicy
    COPIED_ATTRIBUTES = %i[explanation genre_id priority].freeze
    RESET_ATTRIBUTES = { status: 0, deadline_date: nil }.freeze

    def self.build_attributes(original_task)
      copied = COPIED_ATTRIBUTES.each_with_object({}) do |attr, hash|
        hash[attr] = original_task.public_send(attr)
      end

      copied.merge(RESET_ATTRIBUTES).merge(
        name: DuplicateNameStrategy.generate(original_task.name)
      )
    end
  end
end
