require "test_helper"

class ContactsControllerTest < ActionDispatch::IntegrationTest
  test "お問い合わせを保存する" do
    assert_difference "Contact.count", 1 do
      post contacts_path, params: { contact: { name: "名前", email: "a@example.com", body: "内容" } }
    end
    assert_response :success
    assert_match "送信が完了しました", response.body
  end

  test "入力に誤りがあれば保存しない" do
    assert_no_difference "Contact.count" do
      post contacts_path, params: { contact: { name: "", email: "bad", body: "" } }
    end
    assert_response :unprocessable_entity
    assert_select "turbo-frame#contact_form"
  end
end
