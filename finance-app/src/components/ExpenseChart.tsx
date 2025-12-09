import { useSelector } from 'react-redux'
import { RootState } from '@/store'
import { PieChart, Pie, Cell, ResponsiveContainer, Legend } from 'recharts'

export default function ExpenseChart() {
  const transactions = useSelector((state: RootState) => state.transactions.transactions)
  const categories = useSelector((state: RootState) => state.categories.categories)

  const expenseData = categories
    .filter(cat => cat.type === 'expense')
    .map(category => {
      const total = transactions
        .filter(t => t.type === 'expense' && t.category === category.name)
        .reduce((sum, t) => sum + t.amount, 0)
      
      return {
        name: category.name,
        value: total,
        color: category.color
      }
    })
    .filter(item => item.value > 0)

  if (expenseData.length === 0) {
    return (
      <div className="bg-white p-4 md:p-6 rounded-lg shadow">
        <h3 className="text-base md:text-lg font-semibold text-gray-900 mb-4">Expense Breakdown</h3>
        <div className="text-center text-gray-500 py-8">
          No expense data available
        </div>
      </div>
    )
  }

  return (
    <div className="bg-white p-4 md:p-6 rounded-lg shadow">
      <h3 className="text-base md:text-lg font-semibold text-gray-900 mb-4">Expense Breakdown</h3>
      <div className="h-64">
        <ResponsiveContainer width="100%" height="100%">
          <PieChart>
            <Pie
              data={expenseData}
              cx="50%"
              cy="50%"
              outerRadius={80}
              dataKey="value"
            >
              {expenseData.map((entry, index) => (
                <Cell key={`cell-${index}`} fill={entry.color} />
              ))}
            </Pie>
            <Legend />
          </PieChart>
        </ResponsiveContainer>
      </div>
    </div>
  )
}