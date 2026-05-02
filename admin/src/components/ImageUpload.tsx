import React, { useState, useRef } from 'react';
import { Upload, Link as LinkIcon, X, Check, Loader2 } from 'lucide-react';
import api from '../lib/api';
import { cn } from '../lib/utils';
import { toast } from 'sonner';

interface ImageUploadProps {
  value: string;
  onChange: (url: string) => void;
  label?: string;
  className?: string;
}

export default function ImageUpload({ value, onChange, label, className }: ImageUploadProps) {
  const [mode, setMode] = useState<'url' | 'upload'>(value?.startsWith('http') ? 'url' : 'upload');
  const [loading, setLoading] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;

    setLoading(true);
    const formData = new FormData();
    formData.append('file', file);

    try {
      const response = await api.post('/utils/upload', formData, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      onChange(response.data.url);
      toast.success('Téléversement réussi');
    } catch (err) {
      console.error('Upload failed', err);
      toast.error('Échec du téléversement');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className={cn("space-y-2", className)}>
      {label && <label className="block text-sm font-semibold text-brand-text/70">{label}</label>}
      
      <div className="flex gap-2 mb-2">
        <button 
          onClick={() => setMode('upload')}
          className={cn(
            "flex-1 py-2 text-[10px] font-bold uppercase tracking-wider rounded-lg border transition-all flex items-center justify-center gap-2",
            mode === 'upload' ? "bg-brand-primary/10 border-brand-primary text-brand-primary" : "bg-gray-50 border-gray-200 text-gray-400"
          )}
        >
          <Upload size={14} /> Upload
        </button>
        <button 
          onClick={() => setMode('url')}
          className={cn(
            "flex-1 py-2 text-[10px] font-bold uppercase tracking-wider rounded-lg border transition-all flex items-center justify-center gap-2",
            mode === 'url' ? "bg-brand-primary/10 border-brand-primary text-brand-primary" : "bg-gray-50 border-gray-200 text-gray-400"
          )}
        >
          <LinkIcon size={14} /> URL
        </button>
      </div>

      {mode === 'url' ? (
        <div className="relative">
          <input 
            type="text"
            value={value}
            onChange={(e) => onChange(e.target.value)}
            className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 text-sm focus:outline-none focus:ring-2 focus:ring-brand-primary/50"
            placeholder="https://..."
          />
          {value && (
            <div className="absolute right-3 top-1/2 -translate-y-1/2 flex items-center gap-2">
              <div className="w-8 h-8 rounded-lg overflow-hidden border border-gray-200 shadow-sm">
                <img src={value} alt="Preview" className="w-full h-full object-cover" />
              </div>
            </div>
          )}
        </div>
      ) : (
        <div 
          onClick={() => fileInputRef.current?.click()}
          className={cn(
            "relative border-2 border-dashed rounded-2xl p-6 flex flex-col items-center justify-center gap-2 cursor-pointer transition-all min-h-[120px]",
            value ? "border-brand-primary/30 bg-brand-primary/5" : "border-gray-200 bg-gray-50 hover:bg-gray-100"
          )}
        >
          <input 
            type="file" 
            ref={fileInputRef} 
            onChange={handleFileChange} 
            className="hidden" 
            accept="image/*"
          />
          
          {loading ? (
            <Loader2 size={32} className="text-brand-primary animate-spin" />
          ) : value ? (
            <div className="flex flex-col items-center gap-2">
              <div className="w-16 h-16 rounded-xl overflow-hidden border-2 border-white shadow-md">
                <img src={value} alt="Uploaded" className="w-full h-full object-cover" />
              </div>
              <span className="text-[10px] font-bold text-brand-primary flex items-center gap-1">
                <Check size={12} /> MODIFIER L'IMAGE
              </span>
            </div>
          ) : (
            <>
              <Upload size={32} className="text-gray-300" />
              <span className="text-xs font-medium text-gray-400 text-center">Cliquez ou glissez une image ici</span>
            </>
          )}
        </div>
      )}
    </div>
  );
}
