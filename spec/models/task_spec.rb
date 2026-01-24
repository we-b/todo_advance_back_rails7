require 'rails_helper'

RSpec.describe Task, type: :model do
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
end
