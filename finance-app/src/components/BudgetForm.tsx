import { useState } from 'react'
import { useDispatch, useSelector } from 'react-redux'
import { addBudget } from '@/store/budgetSlice'
import { Budget } from '@/types'
import { RootState } from '@/store'
import Button from '@/components/ui/Button'
import Input from '@/components/ui/Input'
import Select from '@/components/ui/Select'

export default function BudgetForm() {
  const dispatch = useDispatch()
  const categories = useSelector((state: RootState) => state.categories.categories)
  const [formData, setFormData] = useState({
    category: '',
    limit: '',
    period: 'monthly' as 'monthly' | 'weekly'
  })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    
    const budget: Budget = {
      id: Date.now().toString(),
      category: formData.category,
      limit: parseFloat(formData.limit),
      spent: 0,
      period: formData.period
    }

    dispatch(addBudget(budget))
    setFormData({ category: '', limit: '', period: 'monthly' })
  }

  const expenseCategories = categories.filter(cat => cat.type === 'expense')

  return (
    <form onSubmit={handleSubmit} className="bg-white p-4 md:p-6 rounded-lg shadow space-y-4">
      <h3 className="text-base md:text-lg font-semibold text-gray-900">Create Budget</h3>
      
      <Select
        label="Category"
        value={formData.category}
        onChange={(e) => setFormData({ ...formData, category: e.target.value })}
        required
      >
        <option value="">Select category</option>
        {expenseCategories.map(category => (
          <option key={category.id} value={category.name}>
            {category.name}
          </option>
        ))}
      </Select>

      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
        <Input
          label="Budget Limit"
          type="number"
          step="0.01"
          value={formData.limit}
          onChange={(e) => setFormData({ ...formData, limit: e.target.value })}
          required
        />
        
        <Select
          label="Period"
          value={formData.period}
          onChange={(e) => setFormData({ ...formData, period: e.target.value as 'monthly' | 'weekly' })}
        >
          <option value="monthly">Monthly</option>
          <option value="weekly">Weekly</option>
        </Select>
      </div>

      <Button type="submit" className="w-full">
        Create Budget
      </Button>
    </form>
  )
}