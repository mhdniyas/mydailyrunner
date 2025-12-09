import { useSelector } from 'react-redux'
import { RootState } from '@/store'
import { LineChart, Line, XAxis, YAxis, CartesianGrid, ResponsiveContainer, Legend } from 'recharts'

export default function MonthlyTrend() {
  const transactions = useSelector((state: RootState) => state.transactions.transactions)

  const monthlyData = transactions.reduce((acc: any, transaction) => {
    const month = transaction.date.substring(0, 7) // YYYY-MM format
    
    if (!acc[month]) {
      acc[month] = { month, income: 0, expense: 0 }
    }
    
    if (transaction.type === 'income') {
      acc[month].income += transaction.amount
    } else {
      acc[month].expense += transaction.amount
    }
    
    return acc
  }, {})

  const chartData = Object.values(monthlyData).sort((a: any, b: any) => 
    a.month.localeCompare(b.month)
  )

  if (chartData.length === 0) {
    return (
      <div className="bg-white p-4 md:p-6 rounded-lg shadow">
        <h3 className="text-base md:text-lg font-semibold text-gray-900 mb-4">Monthly Trend</h3>
        <div className="text-center text-gray-500 py-8">
          No transaction data available
        </div>
      </div>
    )
  }

  return (
    <div className="bg-white p-4 md:p-6 rounded-lg shadow">
      <h3 className="text-base md:text-lg font-semibold text-gray-900 mb-4">Monthly Trend</h3>
      <div className="h-64">
        <ResponsiveContainer width="100%" height="100%">
          <LineChart data={chartData}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis dataKey="month" />
            <YAxis />
            <Legend />
            <Line type="monotone" dataKey="income" stroke="#10b981" strokeWidth={2} />
            <Line type="monotone" dataKey="expense" stroke="#ef4444" strokeWidth={2} />
          </LineChart>
        </ResponsiveContainer>
      </div>
    </div>
  )
}