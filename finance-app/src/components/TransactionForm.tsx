import { useState } from 'react'
import { useDispatch, useSelector } from 'react-redux'
import { addTransaction } from '@/store/transactionSlice'
import { addCategory } from '@/store/categorySlice'
import { Transaction, Category } from '@/types'
import { RootState } from '@/store'
import { Plus, TrendingDown, TrendingUp, Sparkles } from 'lucide-react'
import Button from '@/components/ui/Button'
import Input from '@/components/ui/Input'
import Select from '@/components/ui/Select'

export default function TransactionForm() {
  const dispatch = useDispatch()
  const categories = useSelector((state: RootState) => state.categories.categories)
  const [formData, setFormData] = useState({
    amount: '',
    description: '',
    category: '',
    type: 'expense' as 'income' | 'expense'
  })
  const [showNewCategory, setShowNewCategory] = useState(false)
  const [newCategory, setNewCategory] = useState({ name: '', color: '#3b82f6' })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    
    const transaction: Transaction = {
      id: Date.now().toString(),
      amount: parseFloat(formData.amount),
      description: formData.description,
      category: formData.category,
      type: formData.type,
      date: new Date().toISOString().split('T')[0]
    }

    dispatch(addTransaction(transaction))
    
    // Update budget if expense
    if (transaction.type === 'expense') {
      // This would be handled by middleware in a real app
    }
    
    setFormData({ amount: '', description: '', category: '', type: 'expense' })
  }

  const handleAddCategory = () => {
    if (newCategory.name.trim()) {
      const category: Category = {
        id: Date.now().toString(),
        name: newCategory.name,
        color: newCategory.color,
        type: formData.type
      }
      dispatch(addCategory(category))
      setFormData({ ...formData, category: newCategory.name })
      setNewCategory({ name: '', color: '#3b82f6' })
      setShowNewCategory(false)
    }
  }

  return (
    <div className="bg-white p-3 md:p-6 rounded-xl shadow-lg space-y-4">
      <h3 className="text-lg md:text-xl font-bold text-gray-900 mb-4">Add Transaction</h3>
      
      <form onSubmit={handleSubmit} className="space-y-4">
      
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 md:gap-4">
        <Input
          label="Amount"
          type="number"
          step="0.01"
          value={formData.amount}
          onChange={(e) => setFormData({ ...formData, amount: e.target.value })}
          required
        />
        
          <Select
            label="Type"
            value={formData.type}
            onChange={(e) => {
              setFormData({ ...formData, type: e.target.value as 'income' | 'expense', category: '' })
              setShowNewCategory(false)
            }}
          >
            <option value="expense">📉 Expense</option>
            <option value="income">📈 Income</option>
          </Select>
        </div>

        <Input
          label="Description"
          value={formData.description}
          onChange={(e) => setFormData({ ...formData, description: e.target.value })}
          placeholder="Enter transaction description"
          required
        />

        <div className="space-y-2">
          <div className="flex items-center justify-between">
            <label className="block text-sm font-medium text-gray-700">Category</label>
            <Button
              type="button"
              variant="secondary"
              size="sm"
              onClick={() => setShowNewCategory(!showNewCategory)}
              className="text-xs"
            >
              <Plus className="h-3 w-3 mr-1" />
              New
            </Button>
          </div>
          
          {!showNewCategory ? (
            <Select
              value={formData.category}
              onChange={(e) => setFormData({ ...formData, category: e.target.value })}
              required
            >
              <option value="">Select category</option>
              {categories
                .filter(cat => cat.type === formData.type)
                .map(category => (
                  <option key={category.id} value={category.name}>
                    {category.name}
                  </option>
                ))}
            </Select>
          ) : (
            <div className="bg-gray-50 p-3 rounded-lg space-y-3">
              <div className="grid grid-cols-1 sm:grid-cols-3 gap-2">
                <div className="sm:col-span-2">
                  <Input
                    label="Category Name"
                    value={newCategory.name}
                    onChange={(e) => setNewCategory({ ...newCategory, name: e.target.value })}
                    placeholder="Enter category name"
                  />
                </div>
                <div>
                  <label className="block text-sm font-medium text-gray-700 mb-1">Color</label>
                  <input
                    type="color"
                    value={newCategory.color}
                    onChange={(e) => setNewCategory({ ...newCategory, color: e.target.value })}
                    className="w-full h-10 rounded-lg border border-gray-300 cursor-pointer"
                  />
                </div>
              </div>
              <div className="flex gap-2">
                <Button
                  type="button"
                  onClick={handleAddCategory}
                  size="sm"
                  className="flex-1"
                >
                  Add Category
                </Button>
                <Button
                  type="button"
                  variant="secondary"
                  onClick={() => setShowNewCategory(false)}
                  size="sm"
                >
                  Cancel
                </Button>
              </div>
            </div>
          )}
        </div>

        <Button type="submit" className="w-full bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 flex items-center justify-center">
          <Sparkles className="h-4 w-4 mr-2" />
          Add Transaction
        </Button>
      </form>
    </div>
  )
}