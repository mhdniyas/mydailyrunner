import { useSelector, useDispatch } from 'react-redux'
import { RootState } from '@/store'
import { deleteTransaction } from '@/store/transactionSlice'
import { Trash2 } from 'lucide-react'
import Button from '@/components/ui/Button'

export default function TransactionList() {
  const transactions = useSelector((state: RootState) => state.transactions.transactions)
  const dispatch = useDispatch()

  const handleDelete = (id: string) => {
    dispatch(deleteTransaction(id))
  }

  return (
    <div className="bg-white rounded-lg shadow">
      <div className="p-4 md:p-6 border-b">
        <h3 className="text-base md:text-lg font-semibold text-gray-900">Recent Transactions</h3>
      </div>
      
      <div className="divide-y">
        {transactions.length === 0 ? (
          <div className="p-4 md:p-6 text-center text-gray-500">
            No transactions yet. Add your first transaction above.
          </div>
        ) : (
          transactions.map((transaction) => (
            <div key={transaction.id} className="p-3 md:p-4">
              <div className="flex items-start justify-between">
                <div className="flex-1 min-w-0">
                  <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between">
                    <h4 className="font-medium text-gray-900 truncate">{transaction.description}</h4>
                    <span className={`font-semibold text-lg mt-1 sm:mt-0 ${
                      transaction.type === 'income' ? 'text-green-600' : 'text-red-600'
                    }`}>
                      {transaction.type === 'income' ? '+' : '-'}${transaction.amount.toFixed(2)}
                    </span>
                  </div>
                  <div className="flex flex-col sm:flex-row sm:items-center sm:space-x-4 text-sm text-gray-500 mt-1">
                    <span>{transaction.category}</span>
                    <span className="sm:mt-0">{transaction.date}</span>
                  </div>
                </div>
                <Button
                  variant="danger"
                  size="sm"
                  onClick={() => handleDelete(transaction.id)}
                  className="ml-2 flex-shrink-0"
                >
                  <Trash2 className="h-4 w-4" />
                </Button>
              </div>
            </div>
          ))
        )}
      </div>
    </div>
  )
}