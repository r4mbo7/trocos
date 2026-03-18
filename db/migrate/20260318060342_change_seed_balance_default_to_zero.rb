class ChangeSeedBalanceDefaultToZero < ActiveRecord::Migration[8.1]
  def change
    change_column_default :installations, :seed_balance, from: 5.0, to: 0.0
  end
end
