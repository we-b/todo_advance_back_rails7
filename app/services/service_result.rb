# サービスオブジェクトの実行結果を表現するクラス
class ServiceResult
  attr_reader :data, :errors

  def self.success(data = nil)
    new(true, data, [])
  end

  def self.failure(errors)
    new(false, nil, Array(errors))
  end

  def initialize(success, data, errors)
    @success = success
    @data = data
    @errors = errors
  end

  def success?
    @success
  end

  def failure?
    !@success
  end

  # ActiveModel::Errors からエラーメッセージを抽出
  def self.from_model_errors(model)
    failure(model.errors.full_messages)
  end
end
