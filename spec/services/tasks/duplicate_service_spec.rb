require 'rails_helper'

RSpec.describe Tasks::DuplicateService, type: :service do
  include ActiveSupport::Testing::TimeHelpers

  let(:genre) { Genre.create!(name: 'テストジャンル') }

  describe '#call' do
    # ===================================
    # 1. 基本機能テスト
    # ===================================
    describe '基本機能' do
      context '正常系' do
        let(:original_task) do
          Task.create!(
            name: '買い物',
            explanation: 'スーパーで食材を購入する',
            genre: genre,
            priority: :medium,
            status: 1,
            deadline_date: Date.today + 7.days
          )
        end

        it 'タスクの複製が成功する' do
          service = Tasks::DuplicateService.new(original_task)
          result = service.call

          expect(result).to be_persisted
          expect(result).to be_a(Task)
        end

        it '複製されたタスクが別のレコードである' do
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.id).not_to eq(original_task.id)
          expect(duplicated_task).to be_a_new_record.or be_persisted
        end

        it '複製元を変更しても複製先に影響しない' do
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          original_task.update!(name: '変更後の名前')
          duplicated_task.reload

          expect(duplicated_task.name).not_to eq('変更後の名前')
          expect(duplicated_task.name).to eq('買い物(コピー)')
        end
      end
    end

    # ===================================
    # 2. 属性の引き継ぎテスト
    # ===================================
    describe '属性の引き継ぎ' do
      context 'nameの引き継ぎと変換' do
        it '複製元のnameの末尾に「(コピー)」が追加されること' do
          original_task = Task.create!(
            name: '買い物',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq('買い物(コピー)')
        end

        it '空文字列のnameの場合でも「(コピー)」が追加されること' do
          original_task = Task.create!(
            name: '',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq('(コピー)')
        end

        it '既に「(コピー)」が付いているタスクを複製した場合、さらに「(コピー)」が追加されること' do
          original_task = Task.create!(
            name: 'タスク(コピー)',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq('タスク(コピー)(コピー)')
        end

        it '非常に長いnameを持つタスクを複製した場合も「(コピー)」が追加されること' do
          long_name = 'あ' * 250
          original_task = Task.create!(
            name: long_name,
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq("#{long_name}(コピー)")
        end

        it '特殊文字を含むnameの場合も正しく「(コピー)」が追加されること' do
          original_task = Task.create!(
            name: 'タスク<script>alert("XSS")</script>',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq('タスク<script>alert("XSS")</script>(コピー)')
        end

        it '絵文字を含むnameの場合も正しく「(コピー)」が追加されること' do
          original_task = Task.create!(
            name: '買い物🛒',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.name).to eq('買い物🛒(コピー)')
        end
      end

      context 'explanationの引き継ぎ' do
        it '複製元のexplanationがそのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            explanation: 'これは詳細な説明です',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.explanation).to eq('これは詳細な説明です')
        end

        it 'explanationがnilの場合もnilのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            explanation: nil,
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.explanation).to be_nil
        end

        it 'explanationが空文字列の場合も空文字列のまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            explanation: '',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.explanation).to eq('')
        end
      end

      context 'genre_idの引き継ぎ' do
        it '複製元のgenre_idがそのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.genre_id).to eq(genre.id)
          expect(duplicated_task.genre).to eq(genre)
        end

        it '別のgenreに紐づくタスクも正しくgenre_idが複製されること' do
          another_genre = Genre.create!(name: '別ジャンル')
          original_task = Task.create!(
            name: 'タスク',
            genre: another_genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.genre_id).to eq(another_genre.id)
          expect(duplicated_task.genre).to eq(another_genre)
        end
      end

      context 'priorityの引き継ぎ' do
        it 'priority: low (0) の場合、そのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            priority: :low
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.priority).to eq('low')
          expect(duplicated_task.read_attribute_before_type_cast(:priority)).to eq(0)
        end

        it 'priority: medium (1) の場合、そのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            priority: :medium
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.priority).to eq('medium')
          expect(duplicated_task.read_attribute_before_type_cast(:priority)).to eq(1)
        end

        it 'priority: high (2) の場合、そのまま複製されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            priority: :high
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.priority).to eq('high')
          expect(duplicated_task.read_attribute_before_type_cast(:priority)).to eq(2)
        end
      end
    end

    # ===================================
    # 3. 属性のリセットテスト
    # ===================================
    describe '属性のリセット' do
      context 'statusのリセット' do
        it '複製元のstatusに関わらず、複製後は初期ステータス（未着手: 0）になること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            status: 1 # 進行中などの状態
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.status).to eq('not_started')
        end

        it '複製元が「進行中」（status: 1）でも未着手（status: 0）になること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            status: 1
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.status).to eq('not_started')
        end

        it '複製元が「完了」（status: 2）でも未着手（status: 0）になること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            status: 2
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.status).to eq('not_started')
        end
      end

      context 'deadline_dateのリセット' do
        it '複製元にdeadline_dateが設定されていても、複製後はnilになること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            deadline_date: Date.today + 7.days
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.deadline_date).to be_nil
        end

        it '複製元のdeadline_dateがnilの場合も、複製後はnilのままであること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            deadline_date: nil
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.deadline_date).to be_nil
        end

        it '過去の日付がdeadline_dateに設定されていても、複製後はnilになること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            deadline_date: Date.today - 10.days
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.deadline_date).to be_nil
        end
      end
    end

    # ===================================
    # 4. タイムスタンプテスト
    # ===================================
    describe 'タイムスタンプ' do
      context 'created_atの設定' do
        it '複製時の現在時刻がcreated_atに設定されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )

          # 少し時間を空ける
          travel_to(Time.current + 1.hour) do
            service = Tasks::DuplicateService.new(original_task)
            duplicated_task = service.call

            expect(duplicated_task.created_at).to be_within(1.second).of(Time.current)
          end
        end

        it '複製元のcreated_atとは異なる値になること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )

          travel_to(Time.current + 1.hour) do
            service = Tasks::DuplicateService.new(original_task)
            duplicated_task = service.call

            expect(duplicated_task.created_at).not_to eq(original_task.created_at)
          end
        end
      end

      context 'updated_atの設定' do
        it '複製時の現在時刻がupdated_atに設定されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )

          travel_to(Time.current + 1.hour) do
            service = Tasks::DuplicateService.new(original_task)
            duplicated_task = service.call

            expect(duplicated_task.updated_at).to be_within(1.second).of(Time.current)
          end
        end

        it '作成時にcreated_atとupdated_atが同じ値になること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )

          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task.created_at).to be_within(1.second).of(duplicated_task.updated_at)
        end
      end
    end

    # ===================================
    # 5. エッジケーステスト
    # ===================================
    describe 'エッジケース' do
      context '複製元が存在しない場合' do
        it 'nilを渡した場合、NoMethodErrorが発生すること' do
          service = Tasks::DuplicateService.new(nil)

          expect { service.call }.to raise_error(NoMethodError)
        end
      end

      context '全ての属性が最小限のタスク複製' do
        it '必須属性のみを持つタスクを複製できること' do
          original_task = Task.create!(
            name: 'シンプルタスク',
            genre: genre
          )
          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task).to be_persisted
          expect(duplicated_task.name).to eq('シンプルタスク(コピー)')
          expect(duplicated_task.explanation).to be_nil
          expect(duplicated_task.deadline_date).to be_nil
        end
      end

      context 'バリデーションエラー' do
        it 'nameがnilの複製元でも「(コピー)」が追加されて複製されること' do
          original_task = Task.new(
            name: nil,
            genre: genre
          )
          original_task.save(validate: false) # バリデーションを回避して保存

          service = Tasks::DuplicateService.new(original_task)
          duplicated_task = service.call

          expect(duplicated_task).to be_persisted
          expect(duplicated_task.name).to eq('(コピー)')
        end
      end

      context '関連データの扱い' do
        it 'genreが削除されている場合はバリデーションエラーが発生すること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )
          genre.destroy

          service = Tasks::DuplicateService.new(original_task)

          # belongs_toのバリデーションにより複製が失敗する
          expect { service.call }.to raise_error(ActiveRecord::RecordInvalid, /Genre must exist/)
        end
      end

      context '複数回の複製' do
        it '同じタスクを2回複製しても、それぞれ独立したタスクが作成されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre,
            priority: :high
          )

          service1 = Tasks::DuplicateService.new(original_task)
          duplicated_task1 = service1.call

          service2 = Tasks::DuplicateService.new(original_task)
          duplicated_task2 = service2.call

          expect(duplicated_task1.id).not_to eq(duplicated_task2.id)
          expect(duplicated_task1.name).to eq('タスク(コピー)')
          expect(duplicated_task2.name).to eq('タスク(コピー)')
          expect(duplicated_task1.priority).to eq('high')
          expect(duplicated_task2.priority).to eq('high')
        end

        it '複製されたタスクをさらに複製すると「(コピー)(コピー)」となること' do
          original_task = Task.create!(
            name: '元タスク',
            genre: genre
          )

          service1 = Tasks::DuplicateService.new(original_task)
          duplicated_task1 = service1.call

          service2 = Tasks::DuplicateService.new(duplicated_task1)
          duplicated_task2 = service2.call

          expect(duplicated_task1.name).to eq('元タスク(コピー)')
          expect(duplicated_task2.name).to eq('元タスク(コピー)(コピー)')
        end
      end

      context 'データベースへの永続化確認' do
        it '複製されたタスクがデータベースに保存されること' do
          original_task = Task.create!(
            name: 'タスク',
            genre: genre
          )

          expect {
            service = Tasks::DuplicateService.new(original_task)
            service.call
          }.to change { Task.count }.by(1)
        end

        it '複製元のタスクは変更されないこと' do
          original_task = Task.create!(
            name: '元タスク',
            explanation: '元の説明',
            genre: genre,
            priority: :low,
            status: 1,
            deadline_date: Date.today + 7.days
          )
          original_attributes = original_task.attributes.except('updated_at')

          service = Tasks::DuplicateService.new(original_task)
          service.call

          original_task.reload
          current_attributes = original_task.attributes.except('updated_at')

          expect(current_attributes).to eq(original_attributes)
        end
      end
    end
  end
end
