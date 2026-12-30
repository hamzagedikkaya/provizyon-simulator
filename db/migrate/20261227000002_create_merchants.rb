class CreateMerchants < ActiveRecord::Migration[8.1]
  def change
    create_table :merchants do |t|
      t.string :name, null: false
      t.string :gateway, null: false
      t.string :identifier, null: false
      t.jsonb :credentials, null: false, default: {}
      t.string :notification_url
      t.string :probe_url
      t.string :checkout_url
      t.string :refund_url
      t.string :demo_handler
      t.timestamps

      t.index %i[ gateway identifier ], unique: true
      t.index %i[ gateway demo_handler ], unique: true, where: "demo_handler IS NOT NULL"
      t.check_constraint "demo_handler IN ('buggy', 'correct')", name: "merchants_demo_handler_known"
      t.check_constraint "demo_handler IS NOT NULL OR notification_url IS NOT NULL", name: "merchants_notification_url_present"
    end
  end
end
