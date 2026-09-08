require 'rails_helper'

RSpec.describe Tasks::DuplicateService, type: :service do
  let(:genre) { create(:genre) }

  describe '#call' do
    # =====================================
    # カテゴリ1：基本的な複製動作
    # =====================================
    describe '基本的な複製動作' do
      let!(:original_task) do
        create(:task,
          name: 'オリジナルタスク',
          explanation: 'これは元のタスクです',
          genre: genre,
          status: 3,
          priority: :high,
          deadline_date: Date.today + 7.days
        )
      end

      let(:service) { described_class.new(original_task) }
      let(:result) { service.call }

      it 'ServiceResultオブジェクトを返すこと' do
        expect(result).to be_a(ServiceResult)
      end

      it '成功を示すServiceResultを返すこと' do
        expect(result.success?).to be true
      end

      it '新しいTaskオブジェクトを返すこと' do
        expect(result.data).to be_a(Task)
      end

      it '複製されたタスクが保存されていること' do
        expect(result.data.persisted?).to be true
      end

      it '元のタスクと異なるIDを持つこと' do
        expect(result.data.id).not_to eq(original_task.id)
      end

      it 'データベースのタスク数が1つ増えること' do
        expect { service.call }.to change(Task, :count).by(1)
      end

      it '元のタスクが変更されないこと' do
        original_attributes = original_task.attributes.dup
        service.call
        original_task.reload

        expect(original_task.name).to eq(original_attributes['name'])
        expect(original_task.explanation).to eq(original_attributes['explanation'])
        expect(original_task.status).to eq(original_attributes['status'])
        expect(original_task.priority).to eq(original_attributes['priority'])
      end
    end

    # =====================================
    # カテゴリ2：name属性の処理
    # =====================================
    describe 'name属性の処理' do
      it '通常の名前に「（コピー）」が追加されること' do
        task = create(:task, name: 'タスク名', genre: genre)
        result = described_class.new(task).call

        expect(result.data.name).to eq('タスク名（コピー）')
      end

      it '既に「（コピー）」がついている名前の複製' do
        task = create(:task, name: 'タスク名（コピー）', genre: genre)
        result = described_class.new(task).call

        expect(result.data.name).to eq('タスク名（コピー）（コピー）')
      end

      it '空白を含む名前の複製' do
        task = create(:task, name: '重要 タスク', genre: genre)
        result = described_class.new(task).call

        expect(result.data.name).to eq('重要 タスク（コピー）')
      end

      it '日本語・英語混在の名前' do
        task = create(:task, name: 'Task_名前', genre: genre)
        result = described_class.new(task).call

        expect(result.data.name).to eq('Task_名前（コピー）')
      end

      it '長い名前の複製でも「（コピー）」が追加されること' do
        long_name = 'あ' * 100
        task = create(:task, name: long_name, genre: genre)
        result = described_class.new(task).call

        expect(result.data.name).to eq("#{long_name}（コピー）")
      end
    end

    # =====================================
    # カテゴリ3：引き継がれる属性
    # =====================================
    describe '引き継がれる属性' do
      it 'explanationが引き継がれること' do
        task = create(:task,
          explanation: 'これは詳細な説明です',
          genre: genre
        )
        result = described_class.new(task).call

        expect(result.data.explanation).to eq('これは詳細な説明です')
      end

      it 'genre_idが引き継がれること' do
        task = create(:task, genre: genre)
        result = described_class.new(task).call

        expect(result.data.genre_id).to eq(genre.id)
      end

      it 'priorityが引き継がれること（low）' do
        task = create(:task, :low_priority, genre: genre)
        result = described_class.new(task).call

        expect(result.data.priority).to eq('low')
      end

      it 'priorityが引き継がれること（medium）' do
        task = create(:task, priority: :medium, genre: genre)
        result = described_class.new(task).call

        expect(result.data.priority).to eq('medium')
      end

      it 'priorityが引き継がれること（high）' do
        task = create(:task, :high_priority, genre: genre)
        result = described_class.new(task).call

        expect(result.data.priority).to eq('high')
      end
    end

    # =====================================
    # カテゴリ4：特別処理される属性
    # =====================================
    describe '特別処理される属性' do
      it 'statusが必ず0（未着手）になること（元が完了の場合）' do
        task = create(:task, status: 5, genre: genre)
        result = described_class.new(task).call

        expect(result.data.status).to eq(0)
      end

      it 'statusが必ず0になること（元が進行中の場合）' do
        task = create(:task, status: 3, genre: genre)
        result = described_class.new(task).call

        expect(result.data.status).to eq(0)
      end

      it 'statusが必ず0になること（元が1の場合）' do
        task = create(:task, status: 1, genre: genre)
        result = described_class.new(task).call

        expect(result.data.status).to eq(0)
      end

      it 'deadline_dateがnilになること（元に期限がある場合）' do
        task = create(:task, deadline_date: Date.today + 7.days, genre: genre)
        result = described_class.new(task).call

        expect(result.data.deadline_date).to be_nil
      end

      it 'deadline_dateが元々nilの場合もnilのまま' do
        task = create(:task, deadline_date: nil, genre: genre)
        result = described_class.new(task).call

        expect(result.data.deadline_date).to be_nil
      end
    end

    # =====================================
    # カテゴリ5：nilや空値の処理
    # =====================================
    describe 'nilや空値の処理' do
      it 'explanationがnilの場合も複製できること' do
        task = create(:task, explanation: nil, genre: genre)
        result = described_class.new(task).call

        expect(result.success?).to be true
        expect(result.data.explanation).to be_nil
      end

      it 'explanationが空文字の場合も複製できること' do
        task = create(:task, explanation: '', genre: genre)
        result = described_class.new(task).call

        expect(result.success?).to be true
        expect(result.data.explanation).to eq('')
      end
    end

    # =====================================
    # カテゴリ6：関連の検証
    # =====================================
    describe '関連の検証' do
      it '複製後もGenreとの関連が保たれること' do
        task = create(:task, genre: genre)
        result = described_class.new(task).call

        expect(result.data.genre).to be_present
      end

      it '元のタスクと同じGenreに属すること' do
        task = create(:task, genre: genre)
        result = described_class.new(task).call

        expect(result.data.genre).to eq(genre)
        expect(result.data.genre_id).to eq(task.genre_id)
      end
    end

    # =====================================
    # カテゴリ7：バリデーション
    # =====================================
    describe 'バリデーション' do
      it '複製されたタスクがバリデーションを通過すること' do
        task = create(:task, genre: genre)
        result = described_class.new(task).call

        expect(result.data.valid?).to be true
      end

      it '複製後のタスクが保存されていること' do
        task = create(:task, genre: genre)
        result = described_class.new(task).call

        expect(result.data.persisted?).to be true
      end
    end

    # =====================================
    # エラーケース
    # =====================================
    describe 'エラーケース' do
      context '無効なタスクを渡した場合' do
        it 'nilを渡すとエラーになること' do
          expect { described_class.new(nil).call }.to raise_error(ArgumentError)
        end
      end

      context 'Genreが削除されている場合' do
        it 'エラーを返すこと' do
          task = create(:task, genre: genre)
          genre.destroy

          result = described_class.new(task).call

          expect(result.failure?).to be true
          expect(result.errors).to include(/Genre/)
        end
      end
    end

    # =====================================
    # 複数回の複製
    # =====================================
    describe '複数回の複製' do
      it '同じタスクを2回複製できること' do
        task = create(:task, name: '元タスク', genre: genre)

        result1 = described_class.new(task).call
        result2 = described_class.new(task).call

        expect(result1.data.id).not_to eq(result2.data.id)
        expect(result1.data.name).to eq('元タスク（コピー）')
        expect(result2.data.name).to eq('元タスク（コピー）')
      end

      it '複製されたタスクをさらに複製できること' do
        task = create(:task, name: 'タスク', genre: genre)

        result1 = described_class.new(task).call
        duplicated_task = result1.data

        result2 = described_class.new(duplicated_task).call

        expect(result2.data.name).to eq('タスク（コピー）（コピー）')
      end
    end
  end
end
