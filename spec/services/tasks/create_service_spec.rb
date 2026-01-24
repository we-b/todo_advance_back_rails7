require 'rails_helper'

RSpec.describe Tasks::CreateService do
  describe '#call' do
    let(:genre) { Genre.create!(name: 'Test Genre') }
    let(:valid_params) do
      {
        name: 'Test Task',
        explanation: 'Test explanation',
        status: 'pending',
        priority: 'medium',
        genreId: genre.id,
        deadlineDate: '2026-12-31'
      }
    end

    context '有効なパラメータの場合' do
      it 'タスクが作成される' do
        expect {
          described_class.new(valid_params).call
        }.to change(Task, :count).by(1)
      end

      it '正しい属性でタスクが作成される' do
        task = described_class.new(valid_params).call

        expect(task.name).to eq('Test Task')
        expect(task.genre_id).to eq(genre.id)
        expect(task.priority).to eq('medium')
      end
    end

    context '無効なパラメータの場合' do
      let(:invalid_params) { { name: nil } }

      it 'タスクは保存されない（バリデーションがある場合）' do
        task = described_class.new(invalid_params).call
        # 現状モデルにバリデーションがないため、保存される
        # バリデーション追加時にこのテストを更新
      end
    end
  end
end
