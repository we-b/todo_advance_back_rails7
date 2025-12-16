require 'rails_helper'

RSpec.describe 'Tasks API', type: :request do
  let(:genre) { Genre.create!(name: 'テストジャンル') }

  describe 'POST /tasks' do
    context '優先度を指定してタスクを作成する場合' do
      it '優先度「低」でタスクを作成できること' do
        task_params = {
          name: '優先度低のタスク',
          explanation: '説明',
          genreId: genre.id,
          deadlineDate: '2025-12-31',
          priority: 'low'
        }

        post '/tasks', params: task_params

        expect(response).to have_http_status(:success)

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '優先度低のタスク' }

        expect(created_task).not_to be_nil
        expect(created_task['priority']).to eq('low')
      end

      it '優先度「中」でタスクを作成できること' do
        task_params = {
          name: '優先度中のタスク',
          explanation: '説明',
          genreId: genre.id,
          deadlineDate: '2025-12-31',
          priority: 'medium'
        }

        post '/tasks', params: task_params

        expect(response).to have_http_status(:success)

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '優先度中のタスク' }

        expect(created_task).not_to be_nil
        expect(created_task['priority']).to eq('medium')
      end

      it '優先度「高」でタスクを作成できること' do
        task_params = {
          name: '優先度高のタスク',
          explanation: '説明',
          genreId: genre.id,
          deadlineDate: '2025-12-31',
          priority: 'high'
        }

        post '/tasks', params: task_params

        expect(response).to have_http_status(:success)

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '優先度高のタスク' }

        expect(created_task).not_to be_nil
        expect(created_task['priority']).to eq('high')
      end
    end

    context '優先度を指定しない場合' do
      it 'デフォルト値「中」でタスクが作成されること' do
        task_params = {
          name: '優先度未指定のタスク',
          explanation: '説明',
          genreId: genre.id,
          deadlineDate: '2025-12-31'
        }

        post '/tasks', params: task_params

        expect(response).to have_http_status(:success)

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '優先度未指定のタスク' }

        expect(created_task).not_to be_nil
        expect(created_task['priority']).to eq('medium')
      end
    end

    context 'レスポンスJSONの確認' do
      it '作成されたタスクのレスポンスにpriorityフィールドが含まれていること' do
        task_params = {
          name: 'レスポンステスト',
          explanation: '説明',
          genreId: genre.id,
          priority: 'high'
        }

        post '/tasks', params: task_params

        expect(response).to have_http_status(:success)

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == 'レスポンステスト' }

        expect(created_task).to have_key('priority')
        expect(created_task['priority']).to eq('high')
      end
    end
  end

  describe 'GET /tasks' do
    before do
      Task.destroy_all
      Task.create!(name: 'タスク1', genre: genre, priority: :low)
      Task.create!(name: 'タスク2', genre: genre, priority: :medium)
      Task.create!(name: 'タスク3', genre: genre, priority: :high)
    end

    it '一覧取得時のレスポンスにpriorityフィールドが含まれていること' do
      get '/tasks'

      expect(response).to have_http_status(:success)

      json_response = JSON.parse(response.body)

      expect(json_response).to be_an(Array)
      expect(json_response.length).to eq(3)

      json_response.each do |task|
        expect(task).to have_key('priority')
        expect(['low', 'medium', 'high']).to include(task['priority'])
      end
    end
  end

  describe 'PATCH /tasks/:id' do
    let!(:task) { Task.create!(name: '更新前タスク', genre: genre, priority: :low) }

    it '優先度を更新できること' do
      patch "/tasks/#{task.id}", params: { priority: 'high' }

      expect(response).to have_http_status(:success)

      task.reload
      expect(task.priority).to eq('high')

      json_response = JSON.parse(response.body)
      updated_task = json_response.find { |t| t['id'] == task.id }
      expect(updated_task['priority']).to eq('high')
    end
  end

  describe 'POST /tasks/:id/duplicate' do
    describe '正常系' do
      context '基本的な複製処理' do
        let!(:original_task) do
          Task.create!(
            name: '買い物',
            explanation: 'スーパーで食材を購入する',
            genre: genre,
            priority: :high,
            status: 2,
            deadline_date: Date.today + 7.days
          )
        end

        it 'ステータスコード201が返されること' do
          post "/tasks/#{original_task.id}/duplicate"

          expect(response).to have_http_status(:created)
        end

        it 'レスポンスに複製されたタスクのJSONが含まれること' do
          post "/tasks/#{original_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物(コピー)' }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task).to have_key('id')
          expect(duplicated_task).to have_key('name')
          expect(duplicated_task).to have_key('explanation')
          expect(duplicated_task).to have_key('genreId')
          expect(duplicated_task).to have_key('priority')
          expect(duplicated_task).to have_key('status')
          expect(duplicated_task).to have_key('deadlineDate')
        end

        it 'データベースのタスク数が1件増えること' do
          expect {
            post "/tasks/#{original_task.id}/duplicate"
          }.to change { Task.count }.by(1)
        end

        it '複製されたタスクのnameに「(コピー)」が追加されること' do
          post "/tasks/#{original_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物(コピー)' }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task['name']).to eq('買い物(コピー)')
        end

        it '複製元の属性（explanation, genreId, priority）が正しく引き継がれること' do
          post "/tasks/#{original_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物(コピー)' }

          expect(duplicated_task['explanation']).to eq('スーパーで食材を購入する')
          expect(duplicated_task['genreId']).to eq(genre.id)
          expect(duplicated_task['priority']).to eq('high')
        end

        it 'statusが初期ステータス（0: 未着手）にリセットされること' do
          post "/tasks/#{original_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物(コピー)' }

          expect(duplicated_task['status']).to eq('not_started')
        end

        it 'deadlineDateがnilにリセットされること' do
          post "/tasks/#{original_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物(コピー)' }

          expect(duplicated_task['deadlineDate']).to be_nil
        end

        it '複製元のタスクが変更されていないこと' do
          original_attributes = {
            name: original_task.name,
            explanation: original_task.explanation,
            genre_id: original_task.genre_id,
            priority: original_task.priority,
            status: original_task.status,
            deadline_date: original_task.deadline_date
          }

          post "/tasks/#{original_task.id}/duplicate"

          original_task.reload
          expect(original_task.name).to eq(original_attributes[:name])
          expect(original_task.explanation).to eq(original_attributes[:explanation])
          expect(original_task.genre_id).to eq(original_attributes[:genre_id])
          expect(original_task.priority).to eq(original_attributes[:priority])
          expect(original_task.status).to eq(original_attributes[:status])
          expect(original_task.deadline_date).to eq(original_attributes[:deadline_date])
        end
      end

      context '様々な属性値のタスクを複製する場合' do
        it '最小限の属性のみを持つタスクを複製できること' do
          minimal_task = Task.create!(
            name: 'シンプルタスク',
            genre: genre
          )

          post "/tasks/#{minimal_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == 'シンプルタスク(コピー)' }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task['name']).to eq('シンプルタスク(コピー)')
          expect(duplicated_task['explanation']).to be_nil
          expect(duplicated_task['deadlineDate']).to be_nil
        end

        it '非常に長いnameを持つタスクを複製できること' do
          long_name = 'あ' * 250
          long_task = Task.create!(
            name: long_name,
            genre: genre
          )

          post "/tasks/#{long_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == "#{long_name}(コピー)" }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task['name']).to eq("#{long_name}(コピー)")
        end

        it '特殊文字を含むnameのタスクを複製できること' do
          special_task = Task.create!(
            name: 'タスク<script>alert("XSS")</script>',
            explanation: 'SQL\'; DROP TABLE tasks;--',
            genre: genre
          )

          post "/tasks/#{special_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == 'タスク<script>alert("XSS")</script>(コピー)' }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task['name']).to eq('タスク<script>alert("XSS")</script>(コピー)')
          expect(duplicated_task['explanation']).to eq('SQL\'; DROP TABLE tasks;--')
        end

        it '絵文字を含むnameのタスクを複製できること' do
          emoji_task = Task.create!(
            name: '買い物🛒',
            explanation: '野菜🥕と肉🥩を購入',
            genre: genre
          )

          post "/tasks/#{emoji_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '買い物🛒(コピー)' }

          expect(duplicated_task).not_to be_nil
          expect(duplicated_task['name']).to eq('買い物🛒(コピー)')
          expect(duplicated_task['explanation']).to eq('野菜🥕と肉🥩を購入')
        end
      end

      context '各優先度のタスクを複製する場合' do
        it '優先度「低」のタスクを複製できること' do
          low_priority_task = Task.create!(
            name: '低優先度タスク',
            genre: genre,
            priority: :low
          )

          post "/tasks/#{low_priority_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '低優先度タスク(コピー)' }

          expect(duplicated_task['priority']).to eq('low')
        end

        it '優先度「中」のタスクを複製できること' do
          medium_priority_task = Task.create!(
            name: '中優先度タスク',
            genre: genre,
            priority: :medium
          )

          post "/tasks/#{medium_priority_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '中優先度タスク(コピー)' }

          expect(duplicated_task['priority']).to eq('medium')
        end

        it '優先度「高」のタスクを複製できること' do
          high_priority_task = Task.create!(
            name: '高優先度タスク',
            genre: genre,
            priority: :high
          )

          post "/tasks/#{high_priority_task.id}/duplicate"

          expect(response).to have_http_status(:created)

          json_response = JSON.parse(response.body)
          duplicated_task = json_response.find { |task| task['name'] == '高優先度タスク(コピー)' }

          expect(duplicated_task['priority']).to eq('high')
        end
      end
    end

    describe '異常系' do
      context '存在しないタスクIDを指定した場合' do
        it 'ステータスコード404が返されること' do
          non_existent_id = 99999

          post "/tasks/#{non_existent_id}/duplicate"

          expect(response).to have_http_status(:not_found)
        end

        it 'エラーメッセージが返されること' do
          non_existent_id = 99999

          post "/tasks/#{non_existent_id}/duplicate"

          expect(response).to have_http_status(:not_found)
          json_response = JSON.parse(response.body)
          expect(json_response).to have_key('error')
        end
      end

      context '不正なIDフォーマットを指定した場合' do
        it '文字列のIDを指定した場合、ステータスコード404が返されること' do
          post '/tasks/abc/duplicate'

          expect(response).to have_http_status(:not_found)
        end

        it '負の数のIDを指定した場合、ステータスコード404が返されること' do
          post '/tasks/-1/duplicate'

          expect(response).to have_http_status(:not_found)
        end

        it '0のIDを指定した場合、ステータスコード404が返されること' do
          post '/tasks/0/duplicate'

          expect(response).to have_http_status(:not_found)
        end
      end
    end
  end

  describe 'GET /tasks/report' do
    before do
      Task.destroy_all
    end

    context 'タスクが存在しない場合' do
      it 'ステータスコード200が返されること' do
        get '/tasks/report'

        expect(response).to have_http_status(:success)
      end

      it '全タスク数が0であること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['totalCount']).to eq(0)
      end

      it '完了率が0であること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(0)
      end
    end

    context 'タスクが存在する場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 0, priority: :low)
        Task.create!(name: 'タスク2', genre: genre, status: 1, priority: :medium)
        Task.create!(name: 'タスク3', genre: genre, status: 2, priority: :high)
        Task.create!(name: 'タスク4', genre: genre, status: 2, priority: :low)
      end

      it 'ステータスコード200が返されること' do
        get '/tasks/report'

        expect(response).to have_http_status(:success)
      end

      it '全タスク数が正しく返されること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['totalCount']).to eq(4)
      end

      it 'ステータス別タスク数が正しく返されること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['countByStatus']).to eq({
          'not_started' => 1,
          'in_progress' => 1,
          'completed' => 2
        })
      end

      it '完了率が正しく計算されること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(50.0)
      end

      it 'レスポンスに必要なフィールドが含まれていること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('totalCount')
        expect(json_response).to have_key('countByStatus')
        expect(json_response).to have_key('completionRate')
      end
    end

    context '全タスクが完了している場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 2, priority: :low)
        Task.create!(name: 'タスク2', genre: genre, status: 2, priority: :medium)
      end

      it '完了率が100であること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(100.0)
      end
    end

    context '完了タスクがない場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 0, priority: :low)
        Task.create!(name: 'タスク2', genre: genre, status: 1, priority: :medium)
      end

      it '完了率が0であること' do
        get '/tasks/report'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(0.0)
      end
    end
  end
end
