require "test_helper"

class AdminTest < ActiveSupport::TestCase
  test "管理者を登録できる" do
    admin = Admin.new(
      login_id: "test_admin",
      password: "testpassword"
    )

    assert admin.save
  end

  test "正しいパスワードで認証できる" do
    admin = Admin.create!(
      login_id: "test_admin",
      password: "testpassword"
    )

    assert admin.authenticate("testpassword")
  end

  test "誤ったパスワードでは認証できない" do
    admin = Admin.create!(
      login_id: "test_admin",
      password: "testpassword"
    )

    assert_not admin.authenticate("wrongpassword")
  end

  test "パスワードがハッシュ化される" do
    admin = Admin.new(
      login_id: "test_admin",
      password: "testpassword"
    )

    assert_not_equal "testpassword", admin.password_digest
  end

  test "短すぎるパスワードでは登録できない" do
    admin = Admin.new(
      login_id: "test_admin",
      password: "1234"
    )

    assert_not admin.valid?
  end

  test "ログインIDの重複を許可しない" do
    Admin.create!(
      login_id: "test_admin",
      password: "testpassword"
    )

    admin = Admin.new(
      login_id: "test_admin",
      password: "testpassword"
    )

    assert_not admin.valid?
  end
end