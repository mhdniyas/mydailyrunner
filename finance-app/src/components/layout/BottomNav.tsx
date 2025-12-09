import { Link, useLocation } from 'react-router-dom'
import { Home, CreditCard, PiggyBank, BarChart3 } from 'lucide-react'

const navigation = [
  { name: 'Dashboard', href: '/', icon: Home },
  { name: 'Transactions', href: '/transactions', icon: CreditCard },
  { name: 'Budget', href: '/budget', icon: PiggyBank },
  { name: 'Reports', href: '/reports', icon: BarChart3 },
]

export default function BottomNav() {
  const location = useLocation()

  return (
    <nav className="fixed bottom-0 left-0 right-0 bg-gradient-to-r from-pink-500 to-purple-600 shadow-2xl md:hidden z-50 mx-2 mb-2 rounded-2xl" style={{
      boxShadow: 'rgba(0, 0, 0, 0.35) 0px 5px 15px, rgba(245, 73, 144, 0.5) 5px 10px 15px'
    }}>
      <div className="flex items-center justify-around px-4 py-2">
        {navigation.map((item) => {
          const isActive = location.pathname === item.href
          return (
            <Link
              key={item.name}
              to={item.href}
              className={`w-10 h-10 rounded-full flex items-center justify-center text-white transition-all duration-300 hover:-translate-y-1 ${
                isActive ? 'bg-white bg-opacity-20 scale-110' : 'bg-transparent'
              }`}
            >
              <item.icon className="h-5 w-5" />
            </Link>
          )
        })}
      </div>
    </nav>
  )
}