import { createSlice, PayloadAction } from '@reduxjs/toolkit'
import { Budget } from '@/types'

interface BudgetState {
  budgets: Budget[]
}

const initialState: BudgetState = {
  budgets: []
}

const budgetSlice = createSlice({
  name: 'budgets',
  initialState,
  reducers: {
    addBudget: (state, action: PayloadAction<Budget>) => {
      state.budgets.push(action.payload)
    },
    updateBudgetSpent: (state, action: PayloadAction<{ id: string; amount: number }>) => {
      const budget = state.budgets.find(b => b.id === action.payload.id)
      if (budget) {
        budget.spent += action.payload.amount
      }
    },
  },
})

export const { addBudget, updateBudgetSpent } = budgetSlice.actions
export default budgetSlice.reducer