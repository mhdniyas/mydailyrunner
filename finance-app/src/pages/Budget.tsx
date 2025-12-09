import BudgetForm from '@/components/BudgetForm'
import BudgetList from '@/components/BudgetList'

export default function Budget() {
  return (
    <div>
      <h2 className="text-2xl md:text-3xl font-bold text-gray-900 mb-4 md:mb-6">Budget</h2>
      <div className="space-y-6 lg:space-y-0 lg:grid lg:grid-cols-2 lg:gap-6">
        <BudgetForm />
        <BudgetList />
      </div>
    </div>
  )
}