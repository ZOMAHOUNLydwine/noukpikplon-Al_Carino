import { useState, useEffect } from "react";
import api from "../lib/api";
import { Plus, GripVertical, Flag, Edit3, Trash2, Image as ImageIcon, Type, Mic, FileText, HelpCircle, Book } from "lucide-react";
import * as LucideIcons from "lucide-react";
import { Reorder } from "motion/react";
import { cn } from "../lib/utils";
import MediaUpload from "../components/MediaUpload";
import { toast } from "sonner";
import Select from "../components/Select";
import ConfirmModal from "../components/ConfirmModal";

// Helper to get Lucide icon from name
const getIcon = (name: string) => {
  if (!name) return <HelpCircle size={24} />;
  
  // Try exact match
  let Icon = (LucideIcons as any)[name];
  
  // Try PascalCase (e.g. paw-print -> PawPrint)
  if (!Icon) {
    const pascalName = name.split('-').map(part => part.charAt(0).toUpperCase() + part.slice(1)).join('');
    Icon = (LucideIcons as any)[pascalName];
  }

  // Try lowercase match
  if (!Icon) {
    const lowerName = name.toLowerCase();
    const key = Object.keys(LucideIcons).find(k => k.toLowerCase() === lowerName);
    if (key) Icon = (LucideIcons as any)[key];
  }

  if (!Icon) {
    console.log(`Icon not found: ${name}`);
    return <HelpCircle size={24} className="opacity-20" />;
  }
  return <Icon size={24} />;
};

function ExerciseBuilderModal({ lessonId, initialData, onClose, onSave }: { lessonId: number, initialData?: any, onClose: () => void, onSave: (ex: any) => void }) {
  const [type, setType] = useState(initialData?.type || 'IMAGE_SELECT');
  const [question, setQuestion] = useState(initialData?.question || '');
  const [correctAnswer, setCorrectAnswer] = useState(initialData?.correct_answer || '');
  const [options, setOptions] = useState<any[]>(initialData?.options || []);
  const [translation, setTranslation] = useState(initialData?.options?.translation || '');
  const [audioUrl, setAudioUrl] = useState(initialData?.audio_url || '');
  const [imageUrl, setImageUrl] = useState(initialData?.image_url || '');
  const [difficulty, setDifficulty] = useState(initialData?.difficulty || '');
  const [levels, setLevels] = useState<any[]>([]);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    fetchLevels();
  }, []);

  const fetchLevels = async () => {
    try {
      const res = await api.get("/learning/levels");
      setLevels(res.data);
      if (!difficulty && res.data.length > 0) setDifficulty(res.data[0].code);
    } catch (err) {
      console.error(err);
    }
  };

  const addOption = () => setOptions([...options, { text: '', image_url: '' }]);
  const updateOption = (index: number, field: string, value: string) => {
    const newOptions = [...options];
    newOptions[index][field] = value;
    setOptions(newOptions);
  };
  const removeOption = (index: number) => setOptions(options.filter((_, i) => i !== index));

  const handleSave = async () => {
    setLoading(true);
    try {
      const payload: any = {
        lesson_id: lessonId,
        type,
        question,
        correct_answer: correctAnswer,
        audio_url: audioUrl,
        image_url: imageUrl,
        difficulty,
        order: initialData?.order || 0,
      };

      if (type === 'IMAGE_SELECT') {
        payload.options = options;
      } else if (type === 'SPEAK') {
        payload.correct_answer = question;
        payload.options = { translation }; 
      }

      let response;
      if (initialData?.id) {
        response = await api.put(`/learning/exercises/${initialData.id}`, payload);
      } else {
        response = await api.post(`/learning/lessons/${lessonId}/exercises`, payload);
      }
      onSave(response.data);
      onClose();
      toast.success("Exercice enregistré !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de la sauvegarde de l'exercice");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-2xl overflow-visible shadow-2xl flex flex-col max-h-[90vh]">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">Créer un Exercice</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        
        <div className="p-6 overflow-y-auto flex-1">
          <div className="grid grid-cols-3 gap-4 mb-8">
            {[
              { id: 'IMAGE_SELECT', icon: ImageIcon, label: 'QCM Image' },
              { id: 'TRANSLATE', icon: Type, label: 'Traduction' },
              { id: 'SPEAK', icon: Mic, label: 'Prononciation' }
            ].map(t => (
              <button
                key={t.id}
                onClick={() => setType(t.id)}
                className={cn(
                  "p-4 rounded-2xl border-2 flex flex-col items-center gap-3 transition-all",
                  type === t.id 
                    ? "border-brand-primary bg-brand-primary/5 text-brand-primary" 
                    : "border-gray-100 text-gray-500 hover:border-gray-200 hover:bg-gray-50"
                )}
              >
                <t.icon size={32} />
                <span className="font-semibold text-xs uppercase tracking-wider">{t.label}</span>
              </button>
            ))}
          </div>

          <div className="space-y-6">
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Niveau / Difficulté</label>
              <Select 
                options={levels.map(l => ({ value: l.code, label: `${l.code.toUpperCase()} - ${l.name}` }))} 
                value={difficulty} 
                onChange={setDifficulty} 
              />
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <MediaUpload 
                label="Audio de l'exercice (Optionnel)"
                value={audioUrl}
                onChange={setAudioUrl}
                type="audio"
              />
              <MediaUpload 
                label="Image de l'exercice (Optionnel)"
                value={imageUrl}
                onChange={setImageUrl}
                type="image"
              />
            </div>
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">
                {type === 'IMAGE_SELECT' ? 'Question / Instruction' : 
                 type === 'TRANSLATE' ? 'Phrase à traduire (Source)' : 
                 'Texte à prononcer'}
              </label>
              <textarea 
                value={question}
                onChange={(e) => setQuestion(e.target.value)}
                className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium min-h-[80px]" 
                placeholder="Ex: Sélectionnez la bonne image"
              />
            </div>
            
            {type === 'IMAGE_SELECT' && (
              <div className="space-y-4">
                <div className="flex justify-between items-center">
                  <label className="block text-sm font-semibold text-brand-text/70">Options de réponse</label>
                  <button 
                    onClick={addOption}
                    className="text-brand-primary text-xs font-bold hover:underline"
                  >
                    + Ajouter une option
                  </button>
                </div>
                <div className="grid grid-cols-1 gap-3">
                  {options.map((opt, idx) => (
                    <div key={idx} className="flex gap-4 items-start bg-gray-50 p-4 rounded-3xl border border-gray-100 shadow-sm">
                      <div className="flex-1 space-y-4">
                        <div className="space-y-1">
                          <label className="text-[10px] font-black text-brand-text/40 uppercase tracking-widest px-1">Texte de l'option</label>
                          <input 
                            placeholder="Ex: Un chat"
                            value={opt.text}
                            onChange={(e) => updateOption(idx, 'text', e.target.value)}
                            className="w-full bg-white border border-gray-200 rounded-2xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-brand-primary/50"
                          />
                        </div>
                        <MediaUpload 
                          value={opt.image_url} 
                          onChange={(url) => updateOption(idx, 'image_url', url)}
                          label="Image de l'option"
                          type="image"
                        />
                      </div>
                      <div className="flex flex-col gap-2 pt-6">
                        <button 
                          onClick={() => setCorrectAnswer(opt.text)}
                          className={cn(
                            "px-3 py-2 rounded-xl text-[10px] font-black border transition-all shadow-sm",
                            correctAnswer === opt.text 
                              ? "bg-brand-primary text-white border-brand-primary" 
                              : "bg-white text-gray-400 border-gray-200 hover:border-brand-primary/30"
                          )}
                        >
                          CORRECT
                        </button>
                        <button onClick={() => removeOption(idx)} className="text-red-400 hover:text-red-600 p-2 hover:bg-red-50 rounded-xl transition-colors self-center">
                          <Trash2 size={18} />
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            )}

            {type === 'TRANSLATE' && (
              <div>
                <label className="block text-sm font-semibold text-brand-text/70 mb-2">Traduction attendue (Cible)</label>
                <textarea 
                  value={correctAnswer}
                  onChange={(e) => setCorrectAnswer(e.target.value)}
                  className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium min-h-[80px]" 
                  placeholder="La réponse correcte..."
                />
              </div>
            )}

            {type === 'SPEAK' && (
              <div>
                <label className="block text-sm font-semibold text-brand-text/70 mb-2">Traduction (Aide visuelle)</label>
                <input 
                  type="text"
                  value={translation}
                  onChange={(e) => setTranslation(e.target.value)}
                  className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
                  placeholder="La traduction du texte à prononcer"
                />
              </div>
            )}
          </div>
        </div>

        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading || !question}
            className="px-6 py-3 rounded-xl font-semibold bg-brand-primary text-white shadow-lg shadow-brand-primary/30 hover:bg-brand-primary/90 transition-colors disabled:opacity-50"
          >
            {loading ? "CRÉATION..." : "AJOUTER À LA LEÇON"}
          </button>
        </div>
      </div>
    </div>
  );
}

// List of common Lucide icons for the picker
const COMMON_ICONS = [
  { name: 'Star', icon: LucideIcons.Star },
  { name: 'PawPrint', icon: LucideIcons.PawPrint },
  { name: 'Utensils', icon: LucideIcons.Utensils },
  { name: 'Plane', icon: LucideIcons.Plane },
  { name: 'School', icon: LucideIcons.School },
  { name: 'Home', icon: LucideIcons.Home },
  { name: 'Coffee', icon: LucideIcons.Coffee },
  { name: 'Music', icon: LucideIcons.Music },
  { name: 'ShoppingCart', icon: LucideIcons.ShoppingCart },
  { name: 'Dumbbell', icon: LucideIcons.Dumbbell },
  { name: 'Car', icon: LucideIcons.Car },
  { name: 'Heart', icon: LucideIcons.Heart },
  { name: 'Book', icon: LucideIcons.Book },
  { name: 'Camera', icon: LucideIcons.Camera },
];

function LessonModal({ lesson, onClose, onSave }: { lesson: any, onClose: () => void, onSave: (data: any) => void }) {
  const [title, setTitle] = useState(lesson.title);
  const [iconName, setIconName] = useState(lesson.icon_name || "");
  const [type, setType] = useState(lesson.type || "vocabulary");
  const [xp, setXp] = useState(lesson.xp_reward || 10);
  const [gems, setGems] = useState(lesson.gems_reward || 5);
  const [isLevelUp, setIsLevelUp] = useState(lesson.is_level_up || false);
  const [loading, setLoading] = useState(false);

  const handleSave = async () => {
    setLoading(true);
    try {
      const response = await api.put(`/learning/lessons/${lesson.id}`, {
        title,
        icon_name: iconName,
        type,
        order: lesson.order,
        xp_reward: parseInt(xp as any),
        gems_reward: parseInt(gems as any),
        is_level_up: isLevelUp,
        section_id: lesson.section_id
      });
      onSave(response.data);
      onClose();
      toast.success("Leçon mise à jour !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de la sauvegarde");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-lg overflow-visible shadow-2xl flex flex-col max-h-[90vh]">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">Modifier la Leçon</h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-6 overflow-y-auto">
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Titre de la leçon</label>
            <input 
              type="text" 
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>

          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Type de leçon</label>
            <div className="grid grid-cols-2 gap-2 bg-gray-50 p-1 rounded-2xl border border-gray-200">
              {['vocabulary', 'grammar', 'checkpoint', 'bonus'].map((t) => (
                <button
                  key={t}
                  onClick={() => setType(t)}
                  className={cn(
                    "px-4 py-2 rounded-xl text-xs font-bold uppercase tracking-wider transition-all",
                    type === t ? "bg-white text-brand-primary shadow-sm" : "text-gray-400 hover:text-gray-600"
                  )}
                >
                  {t}
                </button>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Récompense XP</label>
              <input 
                type="number" 
                value={xp}
                onChange={(e) => setXp(e.target.value as any)}
                className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
              />
            </div>
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Récompense Diamants</label>
              <input 
                type="number" 
                value={gems}
                onChange={(e) => setGems(e.target.value as any)}
                className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-4">Choisir une icône</label>
            <div className="grid grid-cols-4 gap-3">
              {COMMON_ICONS.map((item) => (
                <button
                  key={item.name}
                  onClick={() => setIconName(item.name)}
                  className={cn(
                    "p-4 rounded-2xl border-2 flex items-center justify-center transition-all",
                    iconName === item.name 
                      ? "border-brand-primary bg-brand-primary/10 text-brand-primary" 
                      : "border-gray-50 bg-gray-50 text-gray-400 hover:border-gray-200"
                  )}
                >
                  <item.icon size={28} />
                </button>
              ))}
            </div>
          </div>

          <div className="flex items-center gap-3 p-4 bg-brand-primary/5 rounded-2xl border border-brand-primary/10">
            <input 
              type="checkbox" 
              id="isLevelUp"
              checked={isLevelUp}
              onChange={(e) => setIsLevelUp(e.target.checked)}
              className="w-5 h-5 rounded-lg accent-brand-primary"
            />
            <label htmlFor="isLevelUp" className="text-sm font-bold text-brand-text/80 cursor-pointer select-none">
              Checkpoint de passage de niveau (A1 → A2, etc.)
            </label>
          </div>
        </div>
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading}
            className="px-6 py-3 rounded-xl font-semibold bg-brand-primary text-white shadow-lg shadow-brand-primary/30 hover:bg-brand-primary/90 transition-colors disabled:opacity-50"
          >
            {loading ? "CHARGEMENT..." : "ENREGISTRER"}
          </button>
        </div>
      </div>
    </div>
  );
}

function SectionModal({ 
  section, 
  languages, 
  levels, 
  defaultLanguageId,
  defaultLevelId,
  onClose, 
  onSave 
}: { 
  section?: any, 
  languages: any[], 
  levels: any[], 
  defaultLanguageId?: any,
  defaultLevelId?: any,
  onClose: () => void, 
  onSave: (data: any) => void 
}) {
  const [title, setTitle] = useState(section?.title || "");
  const [subtitle, setSubtitle] = useState(section?.subtitle || "");
  const [languageId, setLanguageId] = useState(
    section?.language_id || defaultLanguageId || (languages.length > 0 ? languages[0].id : "")
  );
  const [levelId, setLevelId] = useState(
    section?.level_id || defaultLevelId || (levels.length > 0 ? levels[0].id : "")
  );
  const [order, setOrder] = useState(section?.order || 1);
  const [loading, setLoading] = useState(false);

  const handleSave = async () => {
    if (!title) {
      toast.error("Titre requis");
      return;
    }
    setLoading(true);
    try {
      const payload = { 
        title, 
        subtitle, 
        language_id: languageId ? parseInt(languageId.toString()) : null, 
        level_id: levelId ? parseInt(levelId.toString()) : null, 
        order 
      };
      let response;
      if (section?.id && !section.id.toString().startsWith('s-')) {
        response = await api.put(`/learning/sections/${section.id}`, payload);
      } else {
        response = await api.post("/learning/sections", payload);
      }
      onSave(response.data);
      onClose();
      toast.success("Section enregistrée !");
    } catch (err) {
      console.error(err);
      toast.error("Erreur lors de la sauvegarde de la section");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fixed inset-0 bg-brand-text/20 backdrop-blur-sm z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-[32px] w-full max-w-md overflow-visible shadow-2xl flex flex-col">
        <div className="p-6 border-b border-gray-100 flex justify-between items-center bg-gray-50/50">
          <h2 className="text-2xl font-display font-bold text-brand-text">
            {section?.id ? "Modifier la Section" : "Nouvelle Section"}
          </h2>
          <button onClick={onClose} className="p-2 hover:bg-gray-200 rounded-full transition-colors text-gray-500">
            <Plus size={24} className="rotate-45" />
          </button>
        </div>
        <div className="p-6 space-y-4">
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Titre</label>
            <input 
              type="text" 
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Sous-titre / Description</label>
            <input 
              type="text" 
              value={subtitle}
              onChange={(e) => setSubtitle(e.target.value)}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Langue</label>
              <Select 
                options={languages.map(l => ({ value: l.id.toString(), label: l.name }))} 
                value={languageId?.toString() || ""} 
                onChange={(val) => setLanguageId(parseInt(val))} 
              />
            </div>
            <div>
              <label className="block text-sm font-semibold text-brand-text/70 mb-2">Niveau</label>
              <Select 
                options={levels.map(l => ({ value: l.id.toString(), label: l.code.toUpperCase() }))} 
                value={levelId?.toString() || ""} 
                onChange={(val) => setLevelId(parseInt(val))} 
              />
            </div>
          </div>
          <div>
            <label className="block text-sm font-semibold text-brand-text/70 mb-2">Ordre</label>
            <input 
              type="number" 
              value={order}
              onChange={(e) => setOrder(parseInt(e.target.value))}
              className="w-full bg-gray-50 border border-gray-200 rounded-xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-brand-primary/50 transition-all font-medium" 
            />
          </div>
        </div>
        <div className="p-6 border-t border-gray-100 bg-gray-50 flex justify-end gap-3">
          <button onClick={onClose} className="px-6 py-3 rounded-xl font-semibold text-gray-600 hover:bg-gray-200 transition-colors">Annuler</button>
          <button 
            onClick={handleSave}
            disabled={loading}
            className="px-6 py-3 rounded-xl font-semibold bg-brand-primary text-white shadow-lg shadow-brand-primary/30 hover:bg-brand-primary/90 transition-colors disabled:opacity-50"
          >
            {loading ? "CHARGEMENT..." : "ENREGISTRER"}
          </button>
        </div>
      </div>
    </div>
  );
}

export default function ContentManagement() {
  const [sections, setSections] = useState<any[]>([]);
  const [languages, setLanguages] = useState<any[]>([]);
  const [levels, setLevels] = useState<any[]>([]);
  const [selectedLanguage, setSelectedLanguage] = useState<any>(null);
  const [selectedLevel, setSelectedLevel] = useState<any>(null);
  
  const [isBuilderOpen, setIsBuilderOpen] = useState(false);
  const [editingLesson, setEditingLesson] = useState<any>(null);
  const [editingSection, setEditingSection] = useState<any>(null);
  const [isSectionModalOpen, setIsSectionModalOpen] = useState(false);
  
  const [loading, setLoading] = useState(true);
  const [selectedLesson, setSelectedLesson] = useState<any>(null);
  const [exercises, setExercises] = useState<any[]>([]);
  const [editingExercise, setEditingExercise] = useState<any>(null);
  const [confirmConfig, setConfirmConfig] = useState<{
    isOpen: boolean;
    title: string;
    message: string;
    onConfirm: () => void;
    loading?: boolean;
  }>({
    isOpen: false,
    title: "",
    message: "",
    onConfirm: () => {},
  });

  useEffect(() => {
    fetchInitialData();
  }, []);

  useEffect(() => {
    if (selectedLanguage && selectedLevel) {
      fetchSections();
    }
  }, [selectedLanguage, selectedLevel]);

  useEffect(() => {
    if (selectedLesson) {
      fetchExercises(selectedLesson.id);
    }
  }, [selectedLesson]);

  const fetchInitialData = async () => {
    setLoading(true);
    try {
      const [langRes, levelRes] = await Promise.all([
        api.get("/learning/languages"),
        api.get("/learning/levels")
      ]);
      setLanguages(langRes.data);
      setLevels(levelRes.data);
      if (langRes.data.length > 0) setSelectedLanguage(langRes.data[0].id);
      if (levelRes.data.length > 0) setSelectedLevel(levelRes.data[0].id);
    } catch (err) {
      console.error("Failed to fetch initial data", err);
    } finally {
      setLoading(false);
    }
  };

  const fetchSections = async () => {
    try {
      const response = await api.get("/learning/sections", {
        params: {
          language_id: selectedLanguage,
          level_id: selectedLevel
        }
      });
      setSections(response.data);
    } catch (err) {
      console.error("Failed to fetch sections", err);
    }
  };

  const fetchExercises = async (lessonId: number) => {
    try {
      const response = await api.get(`/learning/lessons/${lessonId}/exercises`);
      setExercises(response.data);
    } catch (err) {
      console.error(err);
    }
  };

  const handleDeleteExercise = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer l'exercice ?",
      message: "Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/learning/exercises/${id}`);
          setExercises(exercises.filter(ex => ex.id !== id));
          toast.success("Exercice supprimé");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  const handleDeleteSection = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer la section ?",
      message: "Voulez-vous vraiment supprimer cette section et tout son contenu ? Cette action est irréversible.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/learning/sections/${id}`);
          fetchSections();
          toast.success("Section supprimée");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  const handleDeleteLesson = (id: number) => {
    setConfirmConfig({
      isOpen: true,
      title: "Supprimer la leçon ?",
      message: "Tous les exercices de cette leçon seront également supprimés.",
      onConfirm: async () => {
        setConfirmConfig(prev => ({ ...prev, loading: true }));
        try {
          await api.delete(`/learning/lessons/${id}`);
          fetchSections();
          toast.success("Leçon supprimée");
        } catch (err) {
          toast.error("Erreur lors de la suppression");
        } finally {
          setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} });
        }
      }
    });
  };

  const handleSaveLesson = (updatedLesson: any) => {
    fetchSections(); // Reload to be sure
  };

  if (loading) return <div className="p-8 text-center font-bold">Chargement du contenu...</div>;

  if (selectedLesson) {
    return (
      <div className="space-y-8 pb-10">
        <header className="flex justify-between items-center">
          <div className="flex items-center gap-4">
            <button 
              onClick={() => setSelectedLesson(null)}
              className="w-10 h-10 rounded-full bg-white border border-[#2E7300]/10 flex items-center justify-center hover:bg-gray-50 transition-colors"
            >
              <LucideIcons.ArrowLeft size={20} className="text-[#2E7300]" />
            </button>
            <div>
              <h1 className="text-3xl font-bold tracking-tight">{selectedLesson.title}</h1>
              <p className="opacity-60 mt-1 text-sm font-medium">Gérez les exercices de cette leçon.</p>
            </div>
          </div>
          <button 
            className="bg-brand-primary text-white px-5 py-2.5 rounded-2xl text-sm font-bold shadow-lg shadow-brand-primary/20 flex items-center gap-2 hover:bg-brand-primary/90 transition-colors"
            onClick={() => setIsBuilderOpen(true)}
          >
            <Plus size={16} />
            Ajouter un Exercice
          </button>
        </header>

        <div className="glass rounded-[32px] p-8 bento-shadow flex flex-col border border-[#2E7300]/10">
          <div className="space-y-4">
            {exercises.length === 0 ? (
              <div className="text-center py-20">
                <div className="w-16 h-16 bg-gray-50 rounded-full flex items-center justify-center mx-auto mb-4 text-gray-300">
                  <Book size={32} />
                </div>
                <h3 className="text-lg font-bold text-brand-text">Aucun exercice</h3>
                <p className="text-sm opacity-50 max-w-xs mx-auto mt-2">Commencez par ajouter le premier exercice à cette leçon.</p>
              </div>
            ) : (
              exercises.map((ex, index) => (
                <div key={ex.id} className="bg-white p-4 rounded-2xl border border-gray-100 flex items-center justify-between group hover:border-brand-primary/30 transition-all shadow-sm">
                  <div className="flex items-center gap-4">
                    <div className="w-12 h-12 rounded-xl bg-gray-50 flex items-center justify-center text-brand-primary font-bold border border-gray-100 group-hover:bg-brand-primary group-hover:text-white transition-colors">
                      {index + 1}
                    </div>
                    <div>
                      <h4 className="font-bold text-brand-text capitalize flex items-center gap-2">
                        {ex.type.replace('_', ' ')}
                        <span className="text-[10px] bg-gray-100 px-2 py-0.5 rounded-md text-gray-500 uppercase tracking-wider">{ex.difficulty || 'Normal'}</span>
                      </h4>
                      <p className="text-sm opacity-50 line-clamp-1 max-w-md">{ex.question || ex.question_text || "Contenu de l'exercice"}</p>
                    </div>
                  </div>
                  <div className="flex gap-2">
                    <button 
                      onClick={() => setEditingExercise(ex)}
                      className="p-2.5 hover:bg-gray-100 rounded-xl text-gray-400 hover:text-brand-primary transition-colors"
                    >
                      <Edit3 size={18} />
                    </button>
                    <button 
                      onClick={() => handleDeleteExercise(ex.id)}
                      className="p-2.5 hover:bg-red-50 rounded-xl text-gray-400 hover:text-red-500 transition-colors"
                    >
                      <Trash2 size={18} />
                    </button>
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
        
        {(isBuilderOpen || editingExercise) && (
          <ExerciseBuilderModal 
            lessonId={selectedLesson.id}
            initialData={editingExercise}
            onClose={() => {
              setIsBuilderOpen(false);
              setEditingExercise(null);
            }} 
            onSave={(newEx) => {
              if (editingExercise) {
                setExercises(exercises.map(ex => ex.id === newEx.id ? newEx : ex));
              } else {
                setExercises([...exercises, newEx]);
              }
              setIsBuilderOpen(false);
              setEditingExercise(null);
            }}
          />
        )}

        <ConfirmModal 
          isOpen={confirmConfig.isOpen}
          title={confirmConfig.title}
          message={confirmConfig.message}
          onConfirm={confirmConfig.onConfirm}
          onCancel={() => setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} })}
          loading={confirmConfig.loading}
        />
      </div>
    );
  }

  return (
    <div className="space-y-8 pb-10">
      <header className="flex flex-col md:flex-row md:items-end justify-between gap-6">
        <div className="space-y-4">
          <div>
            <h1 className="text-3xl font-bold tracking-tight">Learning Path</h1>
            <p className="opacity-60 mt-1 text-sm font-medium">Gérez la structure des sections et des leçons.</p>
          </div>
          
          <div className="flex flex-wrap gap-3">
            <div className="w-48">
              <label className="block text-[10px] font-black text-brand-text/40 uppercase tracking-widest mb-1.5 px-1">Langue cible</label>
              <Select 
                options={languages.map(l => ({ value: l.id.toString(), label: l.name }))} 
                value={selectedLanguage?.toString() || ""} 
                onChange={(val) => setSelectedLanguage(parseInt(val))} 
              />
            </div>
            <div className="w-40">
              <label className="block text-[10px] font-black text-brand-text/40 uppercase tracking-widest mb-1.5 px-1">Niveau</label>
              <Select 
                options={levels.map(l => ({ value: l.id.toString(), label: l.code.toUpperCase() }))} 
                value={selectedLevel?.toString() || ""} 
                onChange={(val) => setSelectedLevel(parseInt(val))} 
              />
            </div>
          </div>
        </div>

        <div className="flex gap-3">
          <button 
            className="bg-brand-primary text-white px-5 py-2.5 rounded-2xl text-sm font-bold shadow-lg shadow-brand-primary/20 flex items-center gap-2 hover:bg-brand-primary/90 transition-colors"
            onClick={() => {
              setEditingSection(null);
              setIsSectionModalOpen(true);
            }}
          >
            <Plus size={16} />
            Nouvelle Section
          </button>
        </div>
      </header>

      <div className="space-y-10">
        {sections.length === 0 ? (
          <div className="glass rounded-[32px] p-20 text-center flex flex-col items-center gap-4 border border-dashed border-[#2E7300]/20">
            <div className="w-16 h-16 bg-brand-primary/5 rounded-full flex items-center justify-center text-brand-primary/30">
              <LucideIcons.Layers size={32} />
            </div>
            <div>
              <p className="font-bold text-brand-text">Aucun contenu trouvé</p>
              <p className="text-sm opacity-40 max-w-xs mx-auto mt-1">Il n'y a pas encore de sections pour cette langue et ce niveau.</p>
            </div>
            <button 
              onClick={() => setIsSectionModalOpen(true)}
              className="mt-4 text-brand-primary font-bold text-sm hover:underline"
            >
              + Créer la première section
            </button>
          </div>
        ) : (
          sections.map((section, sIdx) => (
            <div key={section.id} className="space-y-6">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-4">
                  <div className="bg-[#FBFFE2] p-4 rounded-2xl text-[#2E7300] border border-[#2E7300]/10 shadow-sm">
                    <Flag size={28} />
                  </div>
                  <div>
                    <h2 className="text-2xl font-black text-brand-text tracking-tight">Section {section.order}: {section.title}</h2>
                    <p className="text-sm opacity-50 font-medium">{section.subtitle || "Gérez les leçons de cette section."}</p>
                  </div>
                </div>
                <div className="flex gap-2">
                  <button 
                    onClick={() => {
                      setEditingSection(section);
                      setIsSectionModalOpen(true);
                    }}
                    className="p-2.5 hover:bg-white rounded-xl transition-colors text-gray-400 hover:text-brand-primary bento-shadow"
                  >
                    <Edit3 size={18} />
                  </button>
                  <button 
                    onClick={() => handleDeleteSection(section.id)}
                    className="p-2.5 hover:bg-white rounded-xl transition-colors text-gray-400 hover:text-red-500 bento-shadow"
                  >
                    <Trash2 size={18} />
                  </button>
                </div>
              </div>

              <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
                <Reorder.Group axis="y" values={section.lessons} onReorder={(newLessons) => {
                  const newSections = [...sections];
                  newSections[sIdx].lessons = newLessons;
                  setSections(newSections);
                }} className="contents">
                  {section.lessons.map((lesson: any, idx: number) => (
                    <Reorder.Item 
                      key={lesson.id} 
                      value={lesson}
                      className={cn(
                        "bg-white rounded-[32px] p-6 bento-shadow border flex flex-col group transition-all relative overflow-hidden",
                        lesson.type === 'checkpoint' 
                          ? "bg-[#2E7300]/5 border-dashed border-[#2E7300]/20" 
                          : "border-[#2E7300]/10 hover:border-brand-primary/30"
                      )}
                    >
                      <div className="flex justify-between items-start mb-6">
                        <div className={cn(
                          "w-14 h-14 rounded-2xl flex items-center justify-center text-[#2E7300] border border-[#2E7300]/10 shadow-sm group-hover:scale-110 transition-transform",
                          lesson.type === 'checkpoint' ? "bg-white opacity-40" : "bg-[#FBFFE2]"
                        )}>
                          {getIcon(lesson.icon_name)}
                        </div>
                        <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-all transform translate-x-2 group-hover:translate-x-0">
                          <button 
                            onClick={(e) => {
                              e.stopPropagation();
                              setEditingLesson(lesson);
                            }}
                            className="p-2.5 hover:bg-gray-50 rounded-xl text-gray-500 hover:text-brand-primary transition-colors"
                          >
                            <Edit3 size={18} />
                          </button>
                          <button 
                            onClick={(e) => {
                              e.stopPropagation();
                              handleDeleteLesson(lesson.id);
                            }}
                            className="p-2.5 hover:bg-red-50 rounded-xl text-gray-400 hover:text-red-500 transition-colors"
                          >
                            <Trash2 size={18} />
                          </button>
                        </div>
                      </div>
                      
                      <h3 className={cn("text-lg font-bold text-brand-text mb-1", lesson.type === 'checkpoint' && "opacity-40")}>{lesson.title}</h3>
                      <div className="flex items-center gap-2 mb-6">
                        <span className={cn(
                          "text-[10px] font-black px-2 py-0.5 rounded-full uppercase tracking-wider",
                          lesson.type === 'checkpoint' ? "bg-gray-100 text-gray-400" : "bg-brand-primary/10 text-brand-primary"
                        )}>
                          {lesson.type}
                        </span>
                        <span className="text-[10px] font-bold opacity-40 uppercase tracking-widest">
                          {lesson.xp_reward} XP
                        </span>
                      </div>

                      {lesson.type !== 'checkpoint' && (
                        <button 
                          onClick={() => setSelectedLesson(lesson)}
                          className="mt-auto w-full py-3 rounded-2xl bg-gray-50 text-brand-text font-bold text-sm hover:bg-brand-primary hover:text-white transition-all flex items-center justify-center gap-2 border border-gray-100"
                        >
                          Gérer les exercices
                          <LucideIcons.ChevronRight size={16} />
                        </button>
                      )}
                    </Reorder.Item>
                  ))}
                </Reorder.Group>
                
                <button 
                  className="border-2 border-dashed border-[#2E7300]/10 rounded-[32px] p-6 flex flex-col items-center justify-center gap-3 opacity-40 hover:opacity-100 hover:border-brand-primary/30 hover:bg-brand-primary/[0.02] transition-all group min-h-[220px]"
                  onClick={async () => {
                    try {
                      await api.post(`/learning/sections/${section.id}/lessons`, {
                        title: 'Nouvelle leçon',
                        type: 'vocabulary',
                        icon_name: 'Star',
                        order: section.lessons.length + 1,
                        xp_reward: 10,
                        gems_reward: 5,
                        is_level_up: false
                      });
                      fetchSections();
                      toast.success("Leçon ajoutée !");
                    } catch (err) {
                      toast.error("Erreur lors de l'ajout de la leçon");
                    }
                  }}
                >
                  <div className="w-12 h-12 rounded-full bg-gray-100 flex items-center justify-center group-hover:bg-brand-primary/10 group-hover:text-brand-primary transition-colors">
                    <Plus size={24} />
                  </div>
                  <span className="font-bold text-sm">Ajouter une Leçon</span>
                </button>
              </div>
            </div>
          ))
        )}
      </div>

      {isSectionModalOpen && (
        <SectionModal 
          section={editingSection}
          languages={languages}
          levels={levels}
          defaultLanguageId={selectedLanguage}
          defaultLevelId={selectedLevel}
          onClose={() => {
            setIsSectionModalOpen(false);
            setEditingSection(null);
          }}
          onSave={() => {
            fetchSections();
          }}
        />
      )}

      {editingLesson && (
        <LessonModal 
          lesson={editingLesson} 
          onClose={() => setEditingLesson(null)} 
          onSave={handleSaveLesson}
        />
      )}

      <ConfirmModal 
        isOpen={confirmConfig.isOpen}
        title={confirmConfig.title}
        message={confirmConfig.message}
        onConfirm={confirmConfig.onConfirm}
        onCancel={() => setConfirmConfig({ isOpen: false, title: "", message: "", onConfirm: () => {} })}
        loading={confirmConfig.loading}
      />
    </div>
  );
}
