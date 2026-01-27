require 'rails_helper'

RSpec.describe Tasks::ReportService do
  let!(:genre) { Genre.create!(name: 'テストジャンル') }

  describe '#call' do
    context 'タスクが存在する場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク3', genre: genre, status: Task::STATUS_IN_PROGRESS)
        Task.create!(name: 'タスク4', genre: genre, status: Task::STATUS_COMPLETED)
        Task.create!(name: 'タスク5', genre: genre, status: Task::STATUS_COMPLETED)
        Task.create!(name: 'タスク6', genre: genre, status: Task::STATUS_COMPLETED)
      end

      it '統計情報が正しく返されること' do
        result = described_class.call

        expect(result[:total_count]).to eq(6)
        expect(result[:count_by_status][:not_started]).to eq(2)
        expect(result[:count_by_status][:in_progress]).to eq(1)
        expect(result[:count_by_status][:completed]).to eq(3)
        expect(result[:completion_rate]).to eq(50.0)
      end
    end

    context 'タスクが0件の場合' do
      it 'completionRateが0.0になること' do
        result = described_class.call

        expect(result[:total_count]).to eq(0)
        expect(result[:count_by_status][:not_started]).to eq(0)
        expect(result[:count_by_status][:in_progress]).to eq(0)
        expect(result[:count_by_status][:completed]).to eq(0)
        expect(result[:completion_rate]).to eq(0.0)
      end
    end

    context '完了率の計算' do
      it '完了率が小数点以下1桁で返されること' do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク3', genre: genre, status: Task::STATUS_COMPLETED)

        result = described_class.call

        expect(result[:completion_rate]).to eq(33.3)
      end

      it '完了率が100%の場合' do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_COMPLETED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_COMPLETED)

        result = described_class.call

        expect(result[:completion_rate]).to eq(100.0)
      end

      it '完了タスクが0件の場合は0.0になること' do
        Task.create!(name: 'タスク1', genre: genre, status: Task::STATUS_NOT_STARTED)
        Task.create!(name: 'タスク2', genre: genre, status: Task::STATUS_IN_PROGRESS)

        result = described_class.call

        expect(result[:completion_rate]).to eq(0.0)
      end
    end
  end
end
