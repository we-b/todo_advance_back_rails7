module Tasks
  # タスク統計情報の集計サービス
  # 責務: 統計値（全件数・ステータス別件数・完了率）の算出のみ
  class StatsService
    # 完了とみなすステータス値
    COMPLETED_STATUS = 5

    def call
      # GROUP BY による1クエリ集計（全件をメモリに読み込まない）
      counts = Task.group(:status).count

      ServiceResult.success({
        total_count: total_count(counts),
        status_counts: status_counts(counts),
        completion_rate: completion_rate(counts)
      })
    end

    private

    def total_count(counts)
      counts.values.sum
    end

    # statusをキーとした件数のHashを返す（nilは "null" キーに変換）
    def status_counts(counts)
      counts.each_with_object({}) do |(status, count), result|
        result[status.nil? ? 'null' : status.to_s] = count
      end
    end

    # 完了率（%）。タスク0件の場合はゼロ除算を避けて0.0を返す
    def completion_rate(counts)
      total = total_count(counts)
      return 0.0 if total.zero?

      (counts[COMPLETED_STATUS].to_i / total.to_f * 100).round(1)
    end
  end
end
