import { DollarSign, User } from 'lucide-react'

interface HeaderProps {
  onMenuClick: () => void
}

export default function Header({ onMenuClick }: HeaderProps) {
  return (
    <header className="bg-gray-800 shadow-2xl rounded-2xl mx-2 mt-2 sticky top-2 z-40" style={{
      boxShadow: 'rgba(0, 0, 0, 0.35) 0px 5px 15px, rgba(55, 65, 81, 0.5) 5px 10px 15px'
    }}>
      <div className="px-4 md:px-6 py-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center">
            <div className="p-2 bg-primary-50 rounded-xl mr-3">
              <DollarSign className="h-6 w-6 md:h-8 md:w-8 text-primary-600" />
            </div>
            <h1 className="text-xl md:text-2xl font-bold text-white">Finance Manager</h1>
          </div>
          <div className="flex items-center space-x-3">
            <div className="p-2 bg-gray-700 rounded-full hover:bg-gray-600 transition-colors cursor-pointer">
              <User className="h-5 w-5 md:h-6 md:w-6 text-white" />
            </div>
          </div>
        </div>
      </div>
    </header>
  )
}