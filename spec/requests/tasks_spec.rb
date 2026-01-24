require 'rails_helper'

RSpec.describe 'Tasks API', type: :request do
  let!(:genre) { Genre.create!(name: 'テストジャンル') }

  describe 'POST /tasks' do
    context 'priorityパラメータを指定した場合' do
      it 'priority を「高(high)」に指定してタスクを作成できること' do
        expect {
          post '/tasks', params: {
            name: 'テストタスク',
            explanation: 'テスト説明',
            genreId: genre.id,
            priority: 'high'
          }
        }.to change(Task, :count).by(1)

        created_task = Task.last
        expect(created_task.priority).to eq('high')
      end

      it 'priority を「低(low)」に指定してタスクを作成できること' do
        post '/tasks', params: {
          name: 'テストタスク',
          genreId: genre.id,
          priority: 'low'
        }

        created_task = Task.last
        expect(created_task.priority).to eq('low')
      end
    end

    context 'priorityパラメータを指定しない場合' do
      it 'デフォルト値「中(medium)」でタスクが作成されること' do
        post '/tasks', params: {
          name: 'テストタスク',
          genreId: genre.id
        }

        created_task = Task.last
        expect(created_task.priority).to eq('medium')
      end
    end

    context 'レスポンスJSON' do
      it 'レスポンスJSONに作成されたタスクのpriorityが含まれていること' do
        post '/tasks', params: {
          name: 'テストタスク',
          genreId: genre.id,
          priority: 'high'
        }

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)

        # レスポンスは配列形式（全タスク一覧を返す）
        created_task_json = json_response.find { |t| t['name'] == 'テストタスク' }
        expect(created_task_json).to be_present
        expect(created_task_json['priority']).to eq('high')
      end
    end
  end

  describe 'GET /tasks' do
    it 'タスク一覧のレスポンスJSONにpriorityが含まれていること' do
      Task.create!(name: 'タスク1', genre: genre, priority: 'low')
      Task.create!(name: 'タスク2', genre: genre, priority: 'high')

      get '/tasks'

      expect(response).to have_http_status(:ok)
      json_response = JSON.parse(response.body)

      expect(json_response.length).to eq(2)
      expect(json_response.map { |t| t['priority'] }).to contain_exactly('low', 'high')
    end
  end

  describe 'POST /tasks/:id/duplicate' do
    let!(:original_task) do
      Task.create!(
        name: 'オリジナルタスク',
        explanation: 'テスト説明',
        status: 3,
        priority: 'high',
        genre: genre,
        deadline_date: '2026-12-31'
      )
    end

    context '正常系' do
      it 'タスクが複製され、データベースのレコードが1件増えること' do
        expect {
          post "/tasks/#{original_task.id}/duplicate"
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:ok)
      end

      it '複製されたタスクがレスポンスJSONに含まれていること' do
        post "/tasks/#{original_task.id}/duplicate"

        expect(response).to have_http_status(:ok)
        json_response = JSON.parse(response.body)

        duplicated_task_json = json_response.find { |t| t['name'] == 'オリジナルタスク(コピー)' }
        expect(duplicated_task_json).to be_present
        expect(duplicated_task_json['priority']).to eq('high')
        expect(duplicated_task_json['explanation']).to eq('テスト説明')
      end
    end

    context '異常系' do
      it '存在しないIDを指定すると404エラーが返されること' do
        post '/tasks/99999/duplicate'

        expect(response).to have_http_status(:not_found)
      end

      it '無効なID（文字列）を指定すると404エラーが返されること' do
        post '/tasks/invalid_id/duplicate'

        expect(response).to have_http_status(:not_found)
      end

      it '無効なID（負の数）を指定すると404エラーが返されること' do
        post '/tasks/-1/duplicate'

        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
