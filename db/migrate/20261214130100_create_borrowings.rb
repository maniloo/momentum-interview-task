class CreateBorrowings < ActiveRecord::Migration[8.1]
  def change
    create_table :borrowings do |t|
      t.references :book, null: false, foreign_key: { on_delete: :cascade }
      t.references :reader, null: false, foreign_key: true
      t.date :borrow_date, null: false
      t.date :due_date, null: false
      t.date :return_date

      t.timestamps
    end

    add_index :borrowings, :book_id, unique: true, where: "return_date IS NULL",
                                     name: "index_borrowings_on_book_id_active"
  end
end
