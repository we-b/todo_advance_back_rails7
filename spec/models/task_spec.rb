require 'rails_helper'

RSpec.describe Task, type: :model do
  describe 'validations' do
    let(:genre) { Genre.create!(name: 'テストジャンル') }

    it 'nameが存在する場合、バリデーションが通ること' do
      task = Task.new(name: 'テストタスク', genre: genre)
      expect(task).to be_valid
    end

    it 'nameが存在しない場合、バリデーションエラーになること' do
      task = Task.new(name: nil, genre: genre)
      expect(task).not_to be_valid
      expect(task.errors[:name]).to include("can't be blank")
    end

    it 'nameが空文字の場合、バリデーションエラーになること' do
      task = Task.new(name: '', genre: genre)
      expect(task).not_to be_valid
      expect(task.errors[:name]).to include("can't be blank")
    end
  end

  describe 'priority' do
    describe 'enum定義' do
      it '優先度が「低(low)」「中(medium)」「高(high)」のいずれかであること' do
        expect(Task.priorities.keys).to eq(['low', 'medium', 'high'])
      end

      it '優先度の値が low: 0, medium: 1, high: 2 であること' do
        expect(Task.priorities).to eq({ 'low' => 0, 'medium' => 1, 'high' => 2 })
      end
    end

    describe 'デフォルト値' do
      let(:genre) { Genre.create!(name: 'テストジャンル') }

      it '新規タスク作成時に、優先度のデフォルト値が「中(medium)」であること' do
        task = Task.create!(name: 'テストタスク', genre: genre)
        expect(task.priority).to eq('medium')
      end

      it 'priorityを指定しない場合、medium が設定されること' do
        task = Task.new(name: 'テストタスク', genre: genre)
        expect(task.priority).to eq('medium')
      end
    end

    describe '値の設定' do
      let(:genre) { Genre.create!(name: 'テストジャンル') }
      let(:task) { Task.create!(name: 'テストタスク', genre: genre) }

      it '優先度を「低(low)」に設定できること' do
        task.low!
        expect(task.priority).to eq('low')
      end

      it '優先度を「高(high)」に設定できること' do
        task.high!
        expect(task.priority).to eq('high')
      end
    end
  end

  describe '.report_statistics' do
    let(:genre) { Genre.create!(name: 'テストジャンル') }

    context 'タスクが存在する場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク3', genre: genre, status: Task::STATUS_IN_PROGRESS)
        Task.create!(name: 'タスク4', genre: genre, status: Task::STATUS_COMPLETED)
        Task.create!(name: 'タスク5', genre: genre, status: Task::STATUS_COMPLETED)
        Task.create!(name: 'タスク6', genre: genre, status: Task::STATUS_COMPLETED)
      end

      it 'total_countが正しく返されること' do
        result = Task.report_statistics
        expect(result[:total_count]).to eq(6)
      end

      it 'count_by_statusが正しく返されること' do
        result = Task.report_statistics
        expect(result[:count_by_status][:not_started]).to eq(2)
        expect(result[:count_by_status][:in_progress]).to eq(1)
        expect(result[:count_by_status][:completed]).to eq(3)
      end

      it 'ハッシュの構造が正しいこと' do
        result = Task.report_statistics
        expect(result.keys).to contain_exactly(:total_count, :count_by_status)
        expect(result[:count_by_status].keys).to contain_exactly(:not_started, :in_progress, :completed)
      end
    end

    context 'タスクが0件の場合' do
      it '全てのカウントが0になること' do
        result = Task.report_statistics
        expect(result[:total_count]).to eq(0)
        expect(result[:count_by_status][:not_started]).to eq(0)
        expect(result[:count_by_status][:in_progress]).to eq(0)
        expect(result[:count_by_status][:completed]).to eq(0)
      end
    end

    context '特定のステータスのみが存在する場合' do
      it 'not_startedのみの場合' do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_NOT_STARTED)

        result = Task.report_statistics
        expect(result[:total_count]).to eq(2)
        expect(result[:count_by_status][:not_started]).to eq(2)
        expect(result[:count_by_status][:in_progress]).to eq(0)
        expect(result[:count_by_status][:completed]).to eq(0)
      end

      it 'completedのみの場合' do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_COMPLETED)

        result = Task.report_statistics
        expect(result[:total_count]).to eq(1)
        expect(result[:count_by_status][:not_started]).to eq(0)
        expect(result[:count_by_status][:in_progress]).to eq(0)
        expect(result[:count_by_status][:completed]).to eq(1)
      end
    end
  end
end
