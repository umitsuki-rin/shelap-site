require "test_helper"

class ContactTest < ActiveSupport::TestCase
  test "お名前、メールアドレス、お問い合わせ内容は必須" do
    contact = Contact.new
    assert_not contact.valid?
    assert contact.errors.of_kind?(:name, :blank)
    assert contact.errors.of_kind?(:email, :blank)
    assert contact.errors.of_kind?(:body, :blank)
  end

  test "メールアドレスの形式をチェックする" do
    assert_not Contact.new(name: "a", email: "invalid", body: "b").valid?
    assert Contact.new(name: "a", email: "a@example.com", body: "b").valid?
  end

  test "初期状態は未対応" do
    assert_not Contact.new.responded?
  end
end
