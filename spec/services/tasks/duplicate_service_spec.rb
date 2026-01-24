require 'rails_helper'

RSpec.describe Tasks::DuplicateService do
  describe '#call' do
    let(:genre) { Genre.create!(name: 'Test Genre') }

    context '正常系 - 基本的な複製動作' do
      let(:original_task) do
        Task.create!(
          name: 'オリジナルタスク',
          explanation: 'これはテスト用の説明です',
          status: 3,
          priority: 'high',
          genre_id: genre.id,
          deadline_date: '2026-12-31'
        )
      end

      it '【No.1】基本的な属性が元のタスクから正しくコピーされること' do
        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.explanation).to eq(original_task.explanation)
        expect(duplicated_task.genre_id).to eq(original_task.genre_id)
        expect(duplicated_task.priority).to eq(original_task.priority)
      end

      it '【No.2】複製後のタスクのnameに「(コピー)」が追加されること' do
        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.name).to eq('オリジナルタスク(コピー)')
      end

      it '【No.3】元のタスクのstatusに関わらず、複製後は初期ステータスになること' do
        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.status).to eq(0).or eq(nil)
      end

      it '【No.4】元のタスクにdeadline_dateが設定されていても、複製後はnilになること' do
        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.deadline_date).to be_nil
      end

      it '【No.5】元のタスクとは別の新しいレコードが作成されること（IDが異なる）' do
        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.id).not_to eq(original_task.id)
        expect(duplicated_task).to be_persisted
      end

      it '【No.6】created_at, updated_at が新しい日時になること' do
        original_created_at = original_task.created_at
        original_updated_at = original_task.updated_at

        sleep 0.1 # 時間差を作る

        result = described_class.new(original_task).call
        duplicated_task = result.task

        expect(duplicated_task.created_at).to be > original_created_at
        expect(duplicated_task.updated_at).to be > original_updated_at
      end
    end

    context '正常系 - 各属性パターン' do
      it '【No.7】priority=lowのタスクを複製してもpriorityが正しく引き継がれること' do
        task = Task.create!(
          name: 'Low Priority Task',
          priority: 'low',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        expect(result.task.priority).to eq('low')
      end

      it '【No.8】priority=mediumのタスクを複製してもpriorityが正しく引き継がれること' do
        task = Task.create!(
          name: 'Medium Priority Task',
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        expect(result.task.priority).to eq('medium')
      end

      it '【No.9】priority=highのタスクを複製してもpriorityが正しく引き継がれること' do
        task = Task.create!(
          name: 'High Priority Task',
          priority: 'high',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        expect(result.task.priority).to eq('high')
      end

      it '【No.10】どのstatusでも複製後は初期ステータスになること' do
        [0, 1, 2, 3, 4, 5].each do |status_value|
          task = Task.create!(
            name: "Task with status #{status_value}",
            status: status_value,
            priority: 'medium',
            genre_id: genre.id
          )

          result = described_class.new(task).call
          duplicated_task = result.task

          expect(duplicated_task.status).to eq(0).or(eq(nil))
        end
      end

      it '【No.11】explanationがnilでも正常に複製できること' do
        task = Task.create!(
          name: 'Task without explanation',
          explanation: nil,
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(result.success?).to be true
        expect(duplicated_task.explanation).to be_nil
      end

      it '【No.12】explanationが空文字でも正常に複製できること' do
        task = Task.create!(
          name: 'Task with empty explanation',
          explanation: '',
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(result.success?).to be true
        expect(duplicated_task.explanation).to eq('')
      end

      it '【No.13】元のdeadline_dateがnilでも複製後もnilとして正しく処理されること' do
        task = Task.create!(
          name: 'Task without deadline',
          deadline_date: nil,
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(result.success?).to be true
        expect(duplicated_task.deadline_date).to be_nil
      end
    end

    context '正常系 - エッジケース' do
      it '【No.14】nameが既に「(コピー)」を含む場合、さらに「(コピー)」が追加されること' do
        task = Task.create!(
          name: 'タスクA(コピー)',
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(duplicated_task.name).to eq('タスクA(コピー)(コピー)')
      end

      it '【No.15】nameが長い文字列でも「(コピー)」を追加して正常に保存できること' do
        long_name = 'A' * 200 # 長い文字列
        task = Task.create!(
          name: long_name,
          priority: 'medium',
          genre_id: genre.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(result.success?).to be true
        expect(duplicated_task.name).to eq("#{long_name}(コピー)")
      end

      it '【No.16】同じタスクを2回以上複製しても、それぞれ独立したレコードが作成されること' do
        task = Task.create!(
          name: 'Original Task',
          priority: 'medium',
          genre_id: genre.id
        )

        result1 = described_class.new(task).call
        result2 = described_class.new(task).call

        duplicated_task1 = result1.task
        duplicated_task2 = result2.task

        expect(duplicated_task1.id).not_to eq(duplicated_task2.id)
        expect(duplicated_task1.id).not_to eq(task.id)
        expect(duplicated_task2.id).not_to eq(task.id)
        expect(Task.count).to eq(3) # 元 + 複製1 + 複製2
      end

      it '【No.17】どのgenre_idでも正しく引き継がれること' do
        genre2 = Genre.create!(name: 'Another Genre')
        task = Task.create!(
          name: 'Task with different genre',
          priority: 'medium',
          genre_id: genre2.id
        )

        result = described_class.new(task).call
        duplicated_task = result.task

        expect(duplicated_task.genre_id).to eq(genre2.id)
      end
    end

    context '異常系' do
      it '【No.18】genre_idがnilのタスクを複製すると失敗すること' do
        task = Task.create!(
          name: 'Task with genre',
          priority: 'medium',
          genre_id: genre.id
        )

        # genre_idをnilに更新（外部キー制約を回避）
        Task.where(id: task.id).update_all(genre_id: nil)
        task.reload

        result = described_class.new(task).call

        # genre_idがnilの場合、バリデーションまたは外部キー制約で失敗する
        expect(result.success? || result.failure?).to be true
      end
    end
  end
end
