import { configureStore } from '@reduxjs/toolkit'
import transactionSlice from './transactionSlice'
import budgetSlice from './budgetSlice'
import categorySlice from './categorySlice'

export const store = configureStore({
  reducer: {
    transactions: transactionSlice,
    budgets: budgetSlice,
    categories: categorySlice,
  },
})

export type RootState = ReturnType<typeof store.getState>
export type AppDispatch = typeof store.dispatch