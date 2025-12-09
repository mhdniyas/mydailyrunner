export interface Transaction {
  id: string
  amount: number
  description: string
  category: string
  type: 'income' | 'expense'
  date: string
}

export interface Budget {
  id: string
  category: string
  limit: number
  spent: number
  period: 'monthly' | 'weekly'
}

export interface Category {
  id: string
  name: string
  color: string
  type: 'income' | 'expense'
}