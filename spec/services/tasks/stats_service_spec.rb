require 'rails_helper'

RSpec.describe Tasks::StatsService do
  let(:genre) { Genre.create!(name: 'テストジャンル') }
  let(:service) { described_class.new }

  describe '#call' do
    before do
      Task.destroy_all
      Genre.destroy_all
    end

    context 'タスクが存在しない場合' do
      it '全タスク数が0であること' do
        result = service.call

        expect(result[:total_count]).to eq(0)
      end

      it 'ステータス別タスク数が空のハッシュであること' do
        result = service.call

        expect(result[:count_by_status]).to eq({})
      end

      it '完了率が0であること' do
        result = service.call

        expect(result[:completion_rate]).to eq(0)
      end
    end

    context 'タスクが存在する場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 0)
        Task.create!(name: 'タスク2', genre: genre, status: 1)
        Task.create!(name: 'タスク3', genre: genre, status: 2)
        Task.create!(name: 'タスク4', genre: genre, status: 2)
      end

      it '全タスク数が正しく計算されること' do
        result = service.call

        expect(result[:total_count]).to eq(4)
      end

      it 'ステータス別タスク数が正しく計算されること' do
        result = service.call

        expect(result[:count_by_status]).to eq({
          'not_started' => 1,
          'in_progress' => 1,
          'completed' => 2
        })
      end

      it '完了率が正しく計算されること' do
        result = service.call

        expect(result[:completion_rate]).to eq(50.0)
      end
    end

    context '全タスクが完了している場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 2)
        Task.create!(name: 'タスク2', genre: genre, status: 2)
        Task.create!(name: 'タスク3', genre: genre, status: 2)
      end

      it '完了率が100であること' do
        result = service.call

        expect(result[:completion_rate]).to eq(100.0)
      end
    end

    context '完了タスクがない場合' do
      before do
        Task.create!(name: 'タスク1', genre: genre, status: 0)
        Task.create!(name: 'タスク2', genre: genre, status: 1)
      end

      it '完了率が0であること' do
        result = service.call

        expect(result[:completion_rate]).to eq(0.0)
      end
    end

    context '様々なステータスが混在する場合' do
      before do
        3.times { Task.create!(name: 'ステータス0', genre: genre, status: 0) }
        2.times { Task.create!(name: 'ステータス1', genre: genre, status: 1) }
        5.times { Task.create!(name: 'ステータス2', genre: genre, status: 2) }
      end

      it '全タスク数が正しいこと' do
        result = service.call

        expect(result[:total_count]).to eq(10)
      end

      it 'ステータス別タスク数が正しいこと' do
        result = service.call

        expect(result[:count_by_status]).to eq({
          'not_started' => 3,
          'in_progress' => 2,
          'completed' => 5
        })
      end

      it '完了率が正しく計算されること' do
        result = service.call

        expect(result[:completion_rate]).to eq(50.0)
      end
    end
  end
end
