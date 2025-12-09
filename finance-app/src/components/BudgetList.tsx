import { useSelector } from 'react-redux'
import { RootState } from '@/store'

export default function BudgetList() {
  const budgets = useSelector((state: RootState) => state.budgets.budgets)

  return (
    <div className="bg-white rounded-lg shadow">
      <div className="p-4 md:p-6 border-b">
        <h3 className="text-base md:text-lg font-semibold text-gray-900">Budget Overview</h3>
      </div>
      
      <div className="divide-y">
        {budgets.length === 0 ? (
          <div className="p-4 md:p-6 text-center text-gray-500">
            No budgets created yet. Create your first budget above.
          </div>
        ) : (
          budgets.map((budget) => {
            const percentage = (budget.spent / budget.limit) * 100
            const isOverBudget = percentage > 100
            
            return (
              <div key={budget.id} className="p-4">
                <div className="flex justify-between items-start mb-2">
                  <h4 className="font-medium text-gray-900">{budget.category}</h4>
                  <span className="text-sm text-gray-500 capitalize">{budget.period}</span>
                </div>
                
                <div className="flex justify-between items-center mb-2">
                  <span className="text-sm text-gray-600">
                    ${budget.spent.toFixed(2)} / ${budget.limit.toFixed(2)}
                  </span>
                  <span className={`text-sm font-medium ${
                    isOverBudget ? 'text-red-600' : 'text-gray-900'
                  }`}>
                    {percentage.toFixed(0)}%
                  </span>
                </div>
                
                <div className="w-full bg-gray-200 rounded-full h-2">
                  <div
                    className={`h-2 rounded-full transition-all ${
                      isOverBudget ? 'bg-red-500' : 'bg-primary-500'
                    }`}
                    style={{ width: `${Math.min(percentage, 100)}%` }}
                  />
                </div>
                
                {isOverBudget && (
                  <p className="text-sm text-red-600 mt-1">
                    Over budget by ${(budget.spent - budget.limit).toFixed(2)}
                  </p>
                )}
              </div>
            )
          })
        )}
      </div>
    </div>
  )
}