import { createSlice, PayloadAction } from '@reduxjs/toolkit'
import { Category } from '@/types'

interface CategoryState {
  categories: Category[]
}

const initialCategories: Category[] = [
  { id: '1', name: 'Food & Dining', color: '#ef4444', type: 'expense' },
  { id: '2', name: 'Transportation', color: '#f97316', type: 'expense' },
  { id: '3', name: 'Shopping', color: '#eab308', type: 'expense' },
  { id: '4', name: 'Entertainment', color: '#22c55e', type: 'expense' },
  { id: '5', name: 'Bills & Utilities', color: '#3b82f6', type: 'expense' },
  { id: '6', name: 'Healthcare', color: '#8b5cf6', type: 'expense' },
  { id: '7', name: 'Salary', color: '#10b981', type: 'income' },
  { id: '8', name: 'Freelance', color: '#06b6d4', type: 'income' },
  { id: '9', name: 'Investment', color: '#8b5cf6', type: 'income' },
]

const initialState: CategoryState = {
  categories: initialCategories
}

const categorySlice = createSlice({
  name: 'categories',
  initialState,
  reducers: {
    addCategory: (state, action: PayloadAction<Category>) => {
      state.categories.push(action.payload)
    },
  },
})

export const { addCategory } = categorySlice.actions
export default categorySlice.reducer