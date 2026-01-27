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

      it '成功のServiceResultが返されること' do
        result = described_class.new(valid_params).call

        expect(result).to be_success
        expect(result.failure?).to be false
        expect(result.errors).to be_empty
      end

      it '正しい属性でタスクが作成される' do
        result = described_class.new(valid_params).call

        expect(result.task.name).to eq('Test Task')
        expect(result.task.genre_id).to eq(genre.id)
        expect(result.task.priority).to eq('medium')
      end
    end

    context '無効なパラメータの場合' do
      let(:invalid_params) { { name: nil, genreId: genre.id } }

      it 'タスクは作成されない' do
        expect {
          described_class.new(invalid_params).call
        }.not_to change(Task, :count)
      end

      it '失敗のServiceResultが返されること' do
        result = described_class.new(invalid_params).call

        expect(result).to be_failure
        expect(result.success?).to be false
        expect(result.errors).not_to be_empty
        expect(result.errors).to include("Name can't be blank")
      end

      it 'taskオブジェクトが含まれること' do
        result = described_class.new(invalid_params).call

        expect(result.task).to be_present
        expect(result.task).to be_a(Task)
        expect(result.task.persisted?).to be false
      end
    end
  end
end
