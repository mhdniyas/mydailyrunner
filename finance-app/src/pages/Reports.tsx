import ExpenseChart from '@/components/ExpenseChart'
import MonthlyTrend from '@/components/MonthlyTrend'

export default function Reports() {
  return (
    <div>
      <h2 className="text-2xl md:text-3xl font-bold text-gray-900 mb-4 md:mb-6">Reports</h2>
      <div className="space-y-6">
        <MonthlyTrend />
        <ExpenseChart />
      </div>
    </div>
  )
}