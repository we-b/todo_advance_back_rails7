require 'rails_helper'

RSpec.describe Tasks::DuplicateNameStrategy do
  describe '.generate' do
    it '通常の名前に「（コピー）」が追加されること' do
      result = described_class.generate('タスク名')
      expect(result).to eq('タスク名（コピー）')
    end

    it '既に「（コピー）」がついている名前の場合' do
      result = described_class.generate('タスク名（コピー）')
      expect(result).to eq('タスク名（コピー）（コピー）')
    end

    it '空白を含む名前の場合' do
      result = described_class.generate('重要 タスク')
      expect(result).to eq('重要 タスク（コピー）')
    end

    it '日本語・英語混在の名前' do
      result = described_class.generate('Task_名前')
      expect(result).to eq('Task_名前（コピー）')
    end

    it '長い名前の場合' do
      long_name = 'あ' * 100
      result = described_class.generate(long_name)
      expect(result).to eq("#{long_name}（コピー）")
    end
  end
end
