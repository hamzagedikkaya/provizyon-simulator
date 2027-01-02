class CreateActivity < ActiveRecord::Migration[8.1]
  def change
    create_table :api_calls do |t|
      t.references :merchant, foreign_key: true
      t.references :payment, foreign_key: true
      t.string :gateway, null: false
      t.string :operation
      t.string :http_method, null: false
      t.string :path, null: false
      t.text :request_body
      t.integer :response_status
      t.text :response_body
      t.string :outcome, null: false
      t.string :fault
      t.integer :duration_ms, null: false
      t.datetime :created_at, null: false

      t.check_constraint "outcome IN ('accepted', 'unpaid', 'rejected', 'unauthenticated', 'unsupported', 'crashed')", name: "api_calls_outcome_known"
      t.check_constraint "fault IN ('timeout', 'server_error')", name: "api_calls_fault_known"
    end

    create_table :payment_events do |t|
      t.references :payment, null: false, foreign_key: true, index: false
      t.string :kind, null: false
      t.references :subject, polymorphic: true, index: false
      t.jsonb :details, null: false, default: {}
      t.datetime :occurred_at, null: false
      t.datetime :created_at, null: false

      t.index %i[ payment_id id ]
      t.check_constraint "kind IN ('opened', 'state_changed', 'card_submitted', 'api_called', 'delivery_finished', 'customer_returned', 'refunded', 'amount_refused')",
        name: "payment_events_kind_known"
    end

    create_table :settings do |t|
      t.integer :clock_speed, null: false, default: 1
      t.timestamps

      t.check_constraint "id = 1", name: "settings_single_row"
      t.check_constraint "clock_speed > 0", name: "settings_clock_moves_forward"
    end
  end
end
