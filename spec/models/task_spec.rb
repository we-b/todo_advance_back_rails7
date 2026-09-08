require 'rails_helper'

RSpec.describe Task, type: :model do
  describe '優先度（priority）機能' do
    describe 'enum定義' do
      it '優先度が定義されていること' do
        expect(Task.priorities).to eq({ 'low' => 0, 'medium' => 1, 'high' => 2 })
      end

      it '低優先度（low）が設定できること' do
        task = create(:task, priority: :low)
        expect(task.priority).to eq('low')
        expect(task.priority_low?).to be true
      end

      it '中優先度（medium）が設定できること' do
        task = create(:task, priority: :medium)
        expect(task.priority).to eq('medium')
        expect(task.priority_medium?).to be true
      end

      it '高優先度（high）が設定できること' do
        task = create(:task, priority: :high)
        expect(task.priority).to eq('high')
        expect(task.priority_high?).to be true
      end
    end

    describe 'デフォルト値' do
      it '優先度を指定しない場合はmediumになること' do
        genre = create(:genre)
        task = Task.create!(name: 'テスト', genre: genre)
        expect(task.priority).to eq('medium')
      end
    end

    describe '優先度変更メソッド' do
      let(:task) { create(:task, priority: :medium) }

      it 'priority_low! で低優先度に変更できること' do
        expect { task.priority_low! }.to change { task.priority }.from('medium').to('low')
      end

      it 'priority_high! で高優先度に変更できること' do
        expect { task.priority_high! }.to change { task.priority }.from('medium').to('high')
      end
    end

    describe 'スコープ' do
      before do
        create(:task, :low_priority, name: '低優先度1')
        create(:task, :low_priority, name: '低優先度2')
        create(:task, priority: :medium, name: '中優先度1')
        create(:task, priority: :medium, name: '中優先度2')
        create(:task, priority: :medium, name: '中優先度3')
        create(:task, :high_priority, name: '高優先度1')
      end

      it 'priority_low で低優先度タスクのみ取得できること' do
        expect(Task.priority_low.count).to eq(2)
        expect(Task.priority_low.pluck(:name)).to match_array(['低優先度1', '低優先度2'])
      end

      it 'priority_medium で中優先度タスクのみ取得できること' do
        expect(Task.priority_medium.count).to eq(3)
      end

      it 'priority_high で高優先度タスクのみ取得できること' do
        expect(Task.priority_high.count).to eq(1)
        expect(Task.priority_high.first.name).to eq('高優先度1')
      end
    end

    describe 'バリデーション' do
      it '優先度が必須であること' do
        task = build(:task, priority: nil)
        task.valid?
        expect(task.errors[:priority]).to include("can't be blank")
      end

      it '定義された優先度のみ許可すること' do
        task = build(:task)
        expect { task.priority = 'invalid' }.to raise_error(ArgumentError)
      end
    end

    describe '数値での優先度指定' do
      it '0（low）が設定できること' do
        task = create(:task, priority: 0)
        expect(task.priority).to eq('low')
      end

      it '1（medium）が設定できること' do
        task = create(:task, priority: 1)
        expect(task.priority).to eq('medium')
      end

      it '2（high）が設定できること' do
        task = create(:task, priority: 2)
        expect(task.priority).to eq('high')
      end
    end
  end

  describe 'アソシエーション' do
    it 'genreに属していること' do
      task = build(:task)
      expect(task.genre).to be_present
      expect(task).to respond_to(:genre)
    end
  end
end
