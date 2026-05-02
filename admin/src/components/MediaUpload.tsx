import React, { useState, useRef } from 'react';
import { Upload, Link as LinkIcon, X, Check, Loader2, Music, Eye } from 'lucide-react';
import api from '../lib/api';
import { cn } from '../lib/utils';
import { toast } from 'sonner';

interface MediaUploadProps {
  value: string;
  onChange: (url: string) => void;
  label?: string;
  type?: 'image' | 'audio' | 'auto';
  className?: string;
}

export default function MediaUpload({ value, onChange, label, type = 'auto', className }: MediaUploadProps) {
  const [mode, setMode] = useState<'url' | 'upload'>(value?.startsWith('http') ? 'url' : 'upload');
  const [loading, setLoading] = useState(false);
  const fileInputRef = useRef<HTMLInputElement>(null);

  const isAudio = value?.match(/\.(mp3|wav|ogg|m4a)$/i) || value?.includes('audio') || type === 'audio';
  const isImage = value?.match(/\.(jpg|jpeg|png|gif|webp|svg)$/i) || value?.includes('image') || type === 'image' || (!isAudio && type === 'auto');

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
      {label && <label className="block text-xs font-black uppercase opacity-40 mb-2 tracking-widest">{label}</label>}
      
      <div className="flex gap-2 mb-2">
        <button 
          type="button"
          onClick={() => setMode('upload')}
          className={cn(
            "flex-1 py-2 text-[10px] font-bold uppercase tracking-wider rounded-xl border transition-all flex items-center justify-center gap-2",
            mode === 'upload' ? "bg-brand-primary/10 border-brand-primary text-brand-primary shadow-sm" : "bg-white border-gray-100 text-gray-400 hover:bg-gray-50"
          )}
        >
          <Upload size={14} /> Upload
        </button>
        <button 
          type="button"
          onClick={() => setMode('url')}
          className={cn(
            "flex-1 py-2 text-[10px] font-bold uppercase tracking-wider rounded-xl border transition-all flex items-center justify-center gap-2",
            mode === 'url' ? "bg-brand-primary/10 border-brand-primary text-brand-primary shadow-sm" : "bg-white border-gray-100 text-gray-400 hover:bg-gray-50"
          )}
        >
          <LinkIcon size={14} /> URL
        </button>
      </div>

      {mode === 'url' ? (
        <div className="relative group">
          <input 
            type="text"
            value={value}
            onChange={(e) => onChange(e.target.value)}
            className="w-full bg-white border border-gray-100 rounded-xl px-4 py-3 text-sm focus:outline-none focus:ring-2 focus:ring-brand-primary/30 transition-all font-medium bento-shadow"
            placeholder={type === 'audio' ? "https://.../audio.mp3" : "https://.../image.jpg"}
          />
          {value && (
            <div className="absolute right-3 top-1/2 -translate-y-1/2 flex items-center gap-2">
              <div className="w-8 h-8 rounded-lg overflow-hidden border border-gray-100 shadow-sm bg-white flex items-center justify-center">
                {isAudio ? <Music size={16} className="text-brand-primary" /> : <img src={value} alt="Preview" className="w-full h-full object-cover" />}
              </div>
            </div>
          )}
        </div>
      ) : (
        <div 
          onClick={() => fileInputRef.current?.click()}
          className={cn(
            "relative border-2 border-dashed rounded-2xl p-6 flex flex-col items-center justify-center gap-2 cursor-pointer transition-all min-h-[140px] bento-shadow",
            value ? "border-brand-primary/30 bg-brand-primary/5" : "border-gray-100 bg-white hover:border-brand-primary/20 hover:bg-gray-50"
          )}
        >
          <input 
            type="file" 
            ref={fileInputRef} 
            onChange={handleFileChange} 
            className="hidden" 
            accept={type === 'audio' ? "audio/*" : type === 'image' ? "image/*" : "image/*,audio/*"}
          />
          
          {loading ? (
            <div className="flex flex-col items-center gap-3">
              <Loader2 size={32} className="text-brand-primary animate-spin" />
              <span className="text-[10px] font-black uppercase tracking-widest text-brand-primary animate-pulse">Téléversement...</span>
            </div>
          ) : value ? (
            <div className="flex flex-col items-center gap-4 w-full">
              {isAudio ? (
                <div className="w-full bg-white p-3 rounded-xl border border-brand-primary/20 flex items-center gap-3">
                  <div className="w-10 h-10 rounded-lg bg-brand-primary/10 flex items-center justify-center text-brand-primary">
                    <Music size={20} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-[10px] font-bold text-brand-primary truncate uppercase tracking-tighter">{value.split('/').pop()}</p>
                    <audio src={value} controls className="h-6 w-full mt-1 scale-90 origin-left" />
                  </div>
                </div>
              ) : (
                <div className="relative group/img">
                  <div className="w-24 h-24 rounded-2xl overflow-hidden border-4 border-white shadow-xl rotate-3 group-hover/img:rotate-0 transition-transform">
                    <img src={value} alt="Uploaded" className="w-full h-full object-cover" />
                  </div>
                  <div className="absolute -top-2 -right-2 bg-brand-primary text-white p-1.5 rounded-full shadow-lg">
                    <Check size={14} />
                  </div>
                </div>
              )}
              <span className="text-[10px] font-black text-brand-primary uppercase tracking-widest flex items-center gap-2 opacity-60 hover:opacity-100 transition-opacity">
                <Upload size={12} /> Cliquer pour changer
              </span>
            </div>
          ) : (
            <>
              <div className="w-12 h-12 rounded-2xl bg-gray-50 flex items-center justify-center text-gray-300">
                {type === 'audio' ? <Music size={24} /> : <Upload size={24} />}
              </div>
              <div className="text-center">
                <span className="text-xs font-bold text-gray-400">Cliquez ou glissez un fichier ici</span>
                <p className="text-[9px] font-medium text-gray-300 mt-1 uppercase tracking-widest">
                  {type === 'audio' ? "Fichiers MP3, WAV acceptés" : "Images JPG, PNG, WebP acceptées"}
                </p>
              </div>
            </>
          )}
        </div>
      )}
    </div>
  );
}
