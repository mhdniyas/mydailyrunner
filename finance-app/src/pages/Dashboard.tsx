import { useSelector } from 'react-redux'
import { RootState } from '@/store'
import { TrendingUp, TrendingDown, DollarSign, Target } from 'lucide-react'
import ExpenseChart from '@/components/ExpenseChart'

export default function Dashboard() {
  const transactions = useSelector((state: RootState) => state.transactions.transactions)
  const budgets = useSelector((state: RootState) => state.budgets.budgets)

  const totalIncome = transactions
    .filter(t => t.type === 'income')
    .reduce((sum, t) => sum + t.amount, 0)

  const totalExpenses = transactions
    .filter(t => t.type === 'expense')
    .reduce((sum, t) => sum + t.amount, 0)

  const balance = totalIncome - totalExpenses
  const totalBudget = budgets.reduce((sum, b) => sum + b.limit, 0)
  const budgetUsed = budgets.reduce((sum, b) => sum + b.spent, 0)

  const stats = [
    {
      title: 'Total Balance',
      value: balance,
      icon: DollarSign,
      color: balance >= 0 ? 'text-green-600' : 'text-red-600',
      bgColor: balance >= 0 ? 'bg-green-50' : 'bg-red-50',
      iconColor: balance >= 0 ? 'text-green-500' : 'text-red-500'
    },
    {
      title: 'Total Income',
      value: totalIncome,
      icon: TrendingUp,
      color: 'text-green-600',
      bgColor: 'bg-green-50',
      iconColor: 'text-green-500'
    },
    {
      title: 'Total Expenses',
      value: totalExpenses,
      icon: TrendingDown,
      color: 'text-red-600',
      bgColor: 'bg-red-50',
      iconColor: 'text-red-500'
    },
    {
      title: 'Budget Used',
      value: budgetUsed,
      subtitle: `of $${totalBudget.toFixed(2)}`,
      icon: Target,
      color: budgetUsed > totalBudget ? 'text-red-600' : 'text-blue-600',
      bgColor: budgetUsed > totalBudget ? 'bg-red-50' : 'bg-blue-50',
      iconColor: budgetUsed > totalBudget ? 'text-red-500' : 'text-blue-500'
    }
  ]

  return (
    <div>
      <h2 className="text-2xl md:text-3xl font-bold text-gray-900 mb-4 md:mb-6">Dashboard</h2>
      
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 md:gap-6 mb-6">
        {stats.map((stat, index) => {
          const Icon = stat.icon
          return (
            <div key={index} className={`${stat.bgColor} p-3 md:p-6 rounded-xl shadow-lg hover:shadow-xl transform hover:-translate-y-1 transition-all duration-300 border border-opacity-20 bg-gradient-to-br from-white to-opacity-50`}>
              <div className="flex flex-col md:flex-row md:items-center md:justify-between">
                <div className="flex-1">
                  <h3 className="text-xs md:text-sm font-medium text-gray-600 mb-1">{stat.title}</h3>
                  <p className={`text-lg md:text-3xl font-bold ${stat.color} mb-1`}>
                    ${stat.value.toFixed(2)}
                  </p>
                  {stat.subtitle && (
                    <p className="text-xs md:text-sm text-gray-500">{stat.subtitle}</p>
                  )}
                </div>
                <div className={`p-2 md:p-3 rounded-full ${stat.bgColor} shadow-md mt-2 md:mt-0 self-end md:self-auto`}>
                  <Icon className={`h-4 w-4 md:h-6 md:w-6 ${stat.iconColor}`} />
                </div>
              </div>
            </div>
          )
        })}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <ExpenseChart />
        
        <div className="bg-white p-4 md:p-6 rounded-lg shadow">
          <h3 className="text-base md:text-lg font-semibold text-gray-900 mb-4">Recent Activity</h3>
          <div className="space-y-3">
            {transactions.slice(-5).reverse().map((transaction) => (
              <div key={transaction.id} className="flex items-center justify-between py-2 border-b border-gray-100 last:border-0">
                <div>
                  <p className="font-medium text-gray-900">{transaction.description}</p>
                  <p className="text-sm text-gray-500">{transaction.category}</p>
                </div>
                <span className={`font-semibold ${
                  transaction.type === 'income' ? 'text-green-600' : 'text-red-600'
                }`}>
                  {transaction.type === 'income' ? '+' : '-'}${transaction.amount.toFixed(2)}
                </span>
              </div>
            ))}
            {transactions.length === 0 && (
              <p className="text-gray-500 text-center py-4">No transactions yet</p>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}