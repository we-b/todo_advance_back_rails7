require 'rails_helper'

RSpec.describe Tasks::StatsService, type: :service do
  let(:genre) { create(:genre) }

  describe '#call' do
    # =====================================
    # カテゴリ1：戻り値の基本構造
    # =====================================
    describe '戻り値の基本構造' do
      before { create(:task, status: 0, genre: genre) }

      subject(:result) { described_class.new.call }

      it 'ServiceResultオブジェクトを返すこと' do
        expect(result).to be_a(ServiceResult)
      end

      it '成功を示すServiceResultを返すこと' do
        expect(result.success?).to be true
      end

      it 'dataがHashであること' do
        expect(result.data).to be_a(Hash)
      end

      it 'dataがtotal_count / status_counts / completion_rate を持つこと' do
        expect(result.data.keys).to contain_exactly(:total_count, :status_counts, :completion_rate)
      end
    end

    # =====================================
    # カテゴリ2：全タスク数（total_count）
    # =====================================
    describe 'total_count' do
      it 'タスクが0件のとき0になること' do
        result = described_class.new.call
        expect(result.data[:total_count]).to eq(0)
      end

      it 'タスク件数と一致すること' do
        create_list(:task, 5, status: 0, genre: genre)

        result = described_class.new.call
        expect(result.data[:total_count]).to eq(5)
      end

      it 'ステータスが混在していても総数が一致すること' do
        create(:task, status: 0, genre: genre)
        create(:task, status: 3, genre: genre)
        create(:task, status: 5, genre: genre)

        result = described_class.new.call
        expect(result.data[:total_count]).to eq(3)
      end
    end

    # =====================================
    # カテゴリ3：ステータス別タスク数（status_counts）
    # =====================================
    describe 'status_counts' do
      it 'タスクが0件のとき空のHashになること' do
        result = described_class.new.call
        expect(result.data[:status_counts]).to eq({})
      end

      it 'ステータスごとの件数を返すこと' do
        create_list(:task, 2, status: 0, genre: genre)
        create_list(:task, 3, status: 1, genre: genre)
        create(:task, status: 5, genre: genre)

        result = described_class.new.call

        expect(result.data[:status_counts]).to eq(
          '0' => 2,
          '1' => 3,
          '5' => 1
        )
      end

      it 'キーが文字列であること' do
        create(:task, status: 3, genre: genre)

        result = described_class.new.call
        expect(result.data[:status_counts].keys).to all(be_a(String))
      end

      it '該当タスクがないステータスはキーに含まれないこと' do
        create(:task, status: 0, genre: genre)

        result = described_class.new.call
        expect(result.data[:status_counts]).to eq('0' => 1)
      end

      it 'statusがnilのタスクは "null" キーで集計されること' do
        create(:task, status: nil, genre: genre)
        create(:task, status: 0, genre: genre)

        result = described_class.new.call

        expect(result.data[:status_counts]).to eq(
          'null' => 1,
          '0' => 1
        )
      end

      it 'seeds相当の0〜5すべてのステータスを集計できること' do
        (0..5).each { |status| create(:task, status: status, genre: genre) }

        result = described_class.new.call

        expect(result.data[:status_counts]).to eq(
          '0' => 1, '1' => 1, '2' => 1,
          '3' => 1, '4' => 1, '5' => 1
        )
      end
    end

    # =====================================
    # カテゴリ4：完了率（completion_rate）
    # =====================================
    describe 'completion_rate' do
      it 'タスクが0件のとき0.0になること（ゼロ除算しない）' do
        expect { described_class.new.call }.not_to raise_error

        result = described_class.new.call
        expect(result.data[:completion_rate]).to eq(0.0)
      end

      it '完了（status5）が0件のとき0.0になること' do
        create_list(:task, 4, status: 0, genre: genre)

        result = described_class.new.call
        expect(result.data[:completion_rate]).to eq(0.0)
      end

      it '全件が完了（status5）のとき100.0になること' do
        create_list(:task, 3, status: 5, genre: genre)

        result = described_class.new.call
        expect(result.data[:completion_rate]).to eq(100.0)
      end

      it '半分が完了のとき50.0になること' do
        create_list(:task, 2, status: 5, genre: genre)
        create_list(:task, 2, status: 0, genre: genre)

        result = described_class.new.call
        expect(result.data[:completion_rate]).to eq(50.0)
      end

      it '割り切れない場合は小数第1位で四捨五入されること' do
        create(:task, status: 5, genre: genre)
        create_list(:task, 2, status: 0, genre: genre)

        result = described_class.new.call
        # 1 / 3 = 33.333... -> 33.3
        expect(result.data[:completion_rate]).to eq(33.3)
      end

      it '四捨五入で切り上がる場合も正しく丸められること' do
        create_list(:task, 2, status: 5, genre: genre)
        create(:task, status: 0, genre: genre)

        result = described_class.new.call
        # 2 / 3 = 66.666... -> 66.7
        expect(result.data[:completion_rate]).to eq(66.7)
      end

      it 'Float型で返されること' do
        create(:task, status: 5, genre: genre)

        result = described_class.new.call
        expect(result.data[:completion_rate]).to be_a(Float)
      end

      it 'status5以外は完了に含まれないこと' do
        create(:task, status: 4, genre: genre)
        create(:task, status: 5, genre: genre)

        result = described_class.new.call
        # status4 は未完了扱いなので 1 / 2 = 50.0
        expect(result.data[:completion_rate]).to eq(50.0)
      end

      it 'statusがnilのタスクも母数に含まれること' do
        create(:task, status: nil, genre: genre)
        create(:task, status: 5, genre: genre)

        result = described_class.new.call
        expect(result.data[:completion_rate]).to eq(50.0)
      end
    end

    # =====================================
    # カテゴリ5：定数の検証
    # =====================================
    describe '定数' do
      it 'COMPLETED_STATUSが5であること' do
        expect(described_class::COMPLETED_STATUS).to eq(5)
      end
    end

    # =====================================
    # カテゴリ6：パフォーマンス
    # =====================================
    describe 'パフォーマンス' do
      # 実行されたSQLを収集する（スキーマ取得やトランザクション制御は除外）
      def capture_sql
        queries = []
        subscriber = ActiveSupport::Notifications.subscribe('sql.active_record') do |_, _, _, _, payload|
          next if payload[:name] == 'SCHEMA'
          next if payload[:sql].match?(/\A\s*(BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)/i)

          queries << payload[:sql]
        end

        yield

        ActiveSupport::Notifications.unsubscribe(subscriber)
        queries
      end

      it '集計が1クエリで完結すること' do
        create_list(:task, 3, status: 0, genre: genre)

        queries = capture_sql { described_class.new.call }

        expect(queries.size).to eq(1)
      end

      it 'GROUP BY による集計クエリを使うこと（全件をメモリに読み込まない）' do
        create_list(:task, 3, status: 0, genre: genre)

        queries = capture_sql { described_class.new.call }

        expect(queries.first).to match(/GROUP BY/i)
        expect(queries.first).to match(/COUNT/i)
      end
    end
  end
end
