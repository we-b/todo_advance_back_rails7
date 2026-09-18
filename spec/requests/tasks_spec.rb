require 'rails_helper'

RSpec.describe "Tasks API", type: :request do
  let(:genre) { create(:genre) }

  describe "POST /tasks" do
    context '優先度（priority）パラメータ指定あり' do
      it 'priorityパラメータを指定してタスクを作成できること' do
        task_params = {
          name: '優先度テストタスク',
          explanation: 'テスト説明',
          genreId: genre.id,
          deadlineDate: Date.today + 7.days,
          status: 0,
          priority: 'high'  # 高優先度
        }

        expect {
          post '/tasks', params: task_params
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it 'レスポンスJSONに作成されたタスクのpriorityが含まれていること' do
        task_params = {
          name: '優先度レスポンステスト',
          explanation: 'テスト説明',
          genreId: genre.id,
          deadlineDate: Date.today + 7.days,
          status: 0,
          priority: 'low'  # 低優先度
        }

        post '/tasks', params: task_params

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '優先度レスポンステスト' }

        expect(created_task['priority']).to eq('low')
      end

      it '中優先度（medium）を指定できること' do
        task_params = {
          name: '中優先度タスク',
          explanation: 'テスト説明',
          genreId: genre.id,
          deadlineDate: Date.today + 7.days,
          status: 0,
          priority: 'medium'  # 中優先度
        }

        post '/tasks', params: task_params

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '中優先度タスク' }

        expect(created_task['priority']).to eq('medium')
      end

      it '高優先度（high）を指定できること' do
        task_params = {
          name: '高優先度タスク',
          explanation: 'テスト説明',
          genreId: genre.id,
          deadlineDate: Date.today + 7.days,
          status: 0,
          priority: 'high'  # 高優先度
        }

        post '/tasks', params: task_params

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == '高優先度タスク' }

        expect(created_task['priority']).to eq('high')
      end
    end

    context '優先度（priority）パラメータ指定なし' do
      it 'priority未指定時はデフォルト値（medium）で作成されること' do
        task_params = {
          name: 'デフォルト優先度タスク',
          explanation: 'テスト説明',
          genreId: genre.id,
          deadlineDate: Date.today + 7.days,
          status: 0
          # priority指定なし
        }

        post '/tasks', params: task_params

        json_response = JSON.parse(response.body)
        created_task = json_response.find { |task| task['name'] == 'デフォルト優先度タスク' }

        expect(created_task['priority']).to eq('medium')
      end
    end
  end

  describe "GET /tasks" do
    before do
      create(:task, :low_priority, name: '低優先度タスク', genre: genre)
      create(:task, priority: :medium, name: '中優先度タスク', genre: genre)
      create(:task, :high_priority, name: '高優先度タスク', genre: genre)
    end

    it 'レスポンスJSONに各タスクのpriorityが含まれていること' do
      get '/tasks'

      expect(response).to have_http_status(:ok)

      json_response = JSON.parse(response.body)

      expect(json_response).to be_an(Array)
      expect(json_response.length).to eq(3)

      # 各タスクにpriorityフィールドが含まれていることを確認
      json_response.each do |task|
        expect(task).to have_key('priority')
        expect(['low', 'medium', 'high']).to include(task['priority'])
      end
    end
  end

  describe "POST /tasks/:id/duplicate" do
    context '正常系' do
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

      it '存在するタスクを複製できること' do
        expect {
          post "/tasks/#{original_task.id}/duplicate"
        }.to change(Task, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it '複製されたタスクの名前に「（コピー）」が追加されていること' do
        post "/tasks/#{original_task.id}/duplicate"

        json_response = JSON.parse(response.body)
        duplicated_task = json_response.find { |task| task['name'] == 'オリジナルタスク（コピー）' }

        expect(duplicated_task).to be_present
        expect(duplicated_task['name']).to eq('オリジナルタスク（コピー）')
      end

      it '複製されたタスクの属性が元のタスクから引き継がれること' do
        post "/tasks/#{original_task.id}/duplicate"

        json_response = JSON.parse(response.body)
        duplicated_task = json_response.find { |task| task['name'] == 'オリジナルタスク（コピー）' }

        expect(duplicated_task['explanation']).to eq('これは元のタスクです')
        expect(duplicated_task['genreId']).to eq(genre.id)
        expect(duplicated_task['priority']).to eq('high')
      end

      it '複製されたタスクのstatusが必ず0（未着手）になること' do
        post "/tasks/#{original_task.id}/duplicate"

        json_response = JSON.parse(response.body)
        duplicated_task = json_response.find { |task| task['name'] == 'オリジナルタスク（コピー）' }

        expect(duplicated_task['status']).to eq(0)
      end

      it '複製されたタスクのdeadline_dateがnilになること' do
        post "/tasks/#{original_task.id}/duplicate"

        json_response = JSON.parse(response.body)
        duplicated_task = json_response.find { |task| task['name'] == 'オリジナルタスク（コピー）' }

        expect(duplicated_task['deadlineDate']).to be_nil
      end

      it 'レスポンスにすべてのタスク（元+複製）が含まれていること' do
        post "/tasks/#{original_task.id}/duplicate"

        json_response = JSON.parse(response.body)

        expect(json_response).to be_an(Array)
        expect(json_response.length).to eq(2)

        original = json_response.find { |task| task['name'] == 'オリジナルタスク' }
        duplicated = json_response.find { |task| task['name'] == 'オリジナルタスク（コピー）' }

        expect(original).to be_present
        expect(duplicated).to be_present
      end

      it '元のタスクが変更されないこと' do
        post "/tasks/#{original_task.id}/duplicate"

        original_task.reload

        expect(original_task.name).to eq('オリジナルタスク')
        expect(original_task.explanation).to eq('これは元のタスクです')
        expect(original_task.status).to eq(3)
        expect(original_task.priority).to eq('high')
        expect(original_task.deadline_date).to eq(Date.today + 7.days)
      end

      context '異なるpriorityの複製' do
        it 'low priorityのタスクを複製できること' do
          low_task = create(:task, :low_priority, name: 'Low Task', genre: genre)

          post "/tasks/#{low_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated = json_response.find { |task| task['name'] == 'Low Task（コピー）' }

          expect(duplicated['priority']).to eq('low')
        end

        it 'medium priorityのタスクを複製できること' do
          medium_task = create(:task, priority: :medium, name: 'Medium Task', genre: genre)

          post "/tasks/#{medium_task.id}/duplicate"

          json_response = JSON.parse(response.body)
          duplicated = json_response.find { |task| task['name'] == 'Medium Task（コピー）' }

          expect(duplicated['priority']).to eq('medium')
        end
      end

      context '複数回の複製' do
        it '同じタスクを2回複製できること' do
          post "/tasks/#{original_task.id}/duplicate"
          post "/tasks/#{original_task.id}/duplicate"

          expect(Task.where(name: 'オリジナルタスク（コピー）').count).to eq(2)
        end

        it '複製されたタスクをさらに複製できること' do
          post "/tasks/#{original_task.id}/duplicate"

          duplicated_task = Task.find_by(name: 'オリジナルタスク（コピー）')
          post "/tasks/#{duplicated_task.id}/duplicate"

          expect(Task.find_by(name: 'オリジナルタスク（コピー）（コピー）')).to be_present
        end
      end
    end

    context '異常系' do
      it '存在しないタスクIDを指定した場合、404 Not Foundを返すこと' do
        non_existent_id = 99999

        post "/tasks/#{non_existent_id}/duplicate"

        expect(response).to have_http_status(:not_found)
      end

      it 'Genreが削除されているタスクの複製は失敗すること' do
        task = create(:task, name: '無効タスク', genre: genre)
        task_id = task.id

        # Genreを削除（dependent: :destroyによりタスクも削除される）
        genre.destroy

        post "/tasks/#{task_id}/duplicate"

        # タスクも削除されているため404が返される
        expect(response).to have_http_status(:not_found)
      end

      it '無効なIDフォーマットを指定した場合、404を返すこと' do
        post "/tasks/invalid_id/duplicate"

        expect(response).to have_http_status(:not_found)
      end
    end
  end

  describe "GET /tasks/stats" do
    context 'ルーティング' do
      it '/tasks/stats が tasks#show ではなく tasks#stats にルーティングされること' do
        get '/tasks/stats'

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response).to have_key('totalCount')
      end
    end

    context 'タスクが存在する場合' do
      before do
        create_list(:task, 2, status: 0, genre: genre)
        create_list(:task, 3, status: 1, genre: genre)
        create(:task, status: 5, genre: genre)
      end

      it '200 OKを返すこと' do
        get '/tasks/stats'

        expect(response).to have_http_status(:ok)
      end

      it 'レスポンスがtotalCount / statusCounts / completionRate を含むこと' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)

        expect(json_response.keys).to contain_exactly('totalCount', 'statusCounts', 'completionRate')
      end

      it 'totalCountに全タスク数が含まれること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)
        expect(json_response['totalCount']).to eq(6)
      end

      it 'statusCountsにステータス別タスク数が含まれること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)

        expect(json_response['statusCounts']).to eq(
          '0' => 2,
          '1' => 3,
          '5' => 1
        )
      end

      it 'completionRateに完了率が含まれること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)
        # 1 / 6 = 16.666... -> 16.7
        expect(json_response['completionRate']).to eq(16.7)
      end
    end

    context 'タスクが存在しない場合' do
      it '200 OKを返すこと' do
        get '/tasks/stats'

        expect(response).to have_http_status(:ok)
      end

      it 'totalCountが0、statusCountsが空、completionRateが0になること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)

        expect(json_response['totalCount']).to eq(0)
        expect(json_response['statusCounts']).to eq({})
        expect(json_response['completionRate']).to eq(0.0)
      end
    end

    context '全タスクが完了している場合' do
      before { create_list(:task, 4, status: 5, genre: genre) }

      it 'completionRateが100になること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(100.0)
      end
    end

    context 'statusがnilのタスクが混在する場合' do
      before do
        create(:task, status: nil, genre: genre)
        create(:task, status: 5, genre: genre)
      end

      it 'statusCountsに "null" キーで含まれること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)

        expect(json_response['statusCounts']).to eq(
          'null' => 1,
          '5' => 1
        )
      end

      it 'nilのタスクも母数に含めて完了率が計算されること' do
        get '/tasks/stats'

        json_response = JSON.parse(response.body)
        expect(json_response['completionRate']).to eq(50.0)
      end
    end
  end
end
