# Be sure to restart your server when you modify this file.

# Configure parameters to be partially matched (e.g. passw matches password) and filtered from the log file.
# Use this to limit dissemination of sensitive information.
# See the ActiveSupport::ParameterFilter documentation for supported notations and behaviors.
#
# :code を足した理由（本リリース前のコード点検）：
# 二段階認証の6桁の数字と予備の鍵は params[:code] で届くため、
# これまでは本番のログに数字がそのまま残っていた。
# 受付名簿の暗証番号を黒く塗るのと同じで、ログには [FILTERED] とだけ残す。
Rails.application.config.filter_parameters += [
  :passw, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc, :code
]
