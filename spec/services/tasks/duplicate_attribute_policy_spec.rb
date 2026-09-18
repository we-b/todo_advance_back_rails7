require 'rails_helper'

RSpec.describe Tasks::DuplicateAttributePolicy do
  let(:genre) { create(:genre) }
  let(:original_task) do
    create(:task,
      name: 'オリジナルタスク',
      explanation: 'これは元のタスクです',
      genre: genre,
      status: 3,
      priority: :high,
      deadline_date: Date.today + 7.days
    )
  end

  describe '.build_attributes' do
    subject(:attributes) { described_class.build_attributes(original_task) }

    it 'Hashを返すこと' do
      expect(attributes).to be_a(Hash)
    end

    context '名前の変換' do
      it '元の名前に「（コピー）」が追加されること' do
        expect(attributes[:name]).to eq('オリジナルタスク（コピー）')
      end
    end

    context 'コピーされる属性' do
      it 'explanationが引き継がれること' do
        expect(attributes[:explanation]).to eq('これは元のタスクです')
      end

      it 'genre_idが引き継がれること' do
        expect(attributes[:genre_id]).to eq(genre.id)
      end

      it 'priorityが引き継がれること' do
        expect(attributes[:priority]).to eq('high')
      end
    end

    context 'リセットされる属性' do
      it 'statusが0になること' do
        expect(attributes[:status]).to eq(0)
      end

      it 'deadline_dateがnilになること' do
        expect(attributes[:deadline_date]).to be_nil
      end
    end

    context '定数の検証' do
      it 'COPIED_ATTRIBUTESが定義されていること' do
        expect(described_class::COPIED_ATTRIBUTES).to eq(%i[explanation genre_id priority])
      end

      it 'RESET_ATTRIBUTESが定義されていること' do
        expect(described_class::RESET_ATTRIBUTES).to eq({ status: 0, deadline_date: nil })
      end
    end

    context '異なるpriorityの場合' do
      it 'low priorityが引き継がれること' do
        low_task = create(:task, :low_priority, genre: genre)
        attrs = described_class.build_attributes(low_task)
        expect(attrs[:priority]).to eq('low')
      end

      it 'medium priorityが引き継がれること' do
        medium_task = create(:task, priority: :medium, genre: genre)
        attrs = described_class.build_attributes(medium_task)
        expect(attrs[:priority]).to eq('medium')
      end
    end

    context 'nilや空値の処理' do
      it 'explanationがnilの場合もコピーされること' do
        task = create(:task, explanation: nil, genre: genre)
        attrs = described_class.build_attributes(task)
        expect(attrs[:explanation]).to be_nil
      end

      it 'explanationが空文字の場合もコピーされること' do
        task = create(:task, explanation: '', genre: genre)
        attrs = described_class.build_attributes(task)
        expect(attrs[:explanation]).to eq('')
      end
    end
  end
end
