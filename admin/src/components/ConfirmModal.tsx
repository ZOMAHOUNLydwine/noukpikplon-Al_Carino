import { Trash2 } from "lucide-react";

export default function ConfirmModal({ isOpen, title, message, onConfirm, onCancel, loading = false }: { 
  isOpen: boolean, 
  title: string, 
  message: string, 
  onConfirm: () => void, 
  onCancel: () => void,
  loading?: boolean
}) {
  if (!isOpen) return null;
  return (
    <div className="fixed inset-0 bg-[#313C0F]/20 backdrop-blur-sm z-[100] flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-sm overflow-hidden shadow-2xl flex flex-col animate-in fade-in zoom-in duration-200">
        <div className="p-8 text-center">
          <div className="w-16 h-16 bg-red-50 rounded-full flex items-center justify-center mx-auto mb-4 text-red-500">
            <Trash2 size={32} />
          </div>
          <h3 className="text-xl font-bold text-[#313C0F] mb-2">{title}</h3>
          <p className="text-sm text-gray-500">{message}</p>
        </div>
        <div className="p-4 bg-gray-50 flex gap-3">
          <button onClick={onCancel} className="flex-1 px-4 py-3 rounded-2xl font-bold text-gray-500 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={onConfirm} 
            disabled={loading}
            className="flex-1 px-4 py-3 rounded-2xl font-bold bg-red-500 text-white shadow-lg shadow-red-500/20 hover:bg-red-600 transition-colors disabled:opacity-50"
          >
            {loading ? "Suppression..." : "Supprimer"}
          </button>
        </div>
      </div>
    </div>
  );
}
