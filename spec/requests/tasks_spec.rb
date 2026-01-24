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
end
