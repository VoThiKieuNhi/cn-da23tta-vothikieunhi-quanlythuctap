import {
  ArrowLeft, ArrowRight, ArrowUp, ArrowUpRight, Award, Bell, BookOpen, Briefcase, Building2, CalendarCheck, CalendarClock,
  CalendarDays, CalendarX, ChartColumn, ChartLine, ChartPie, Check, ChevronDown, ChevronLeft, ChevronRight,
  ChevronsLeft, ChevronsRight, Circle, CircleAlert, CircleCheck, CircleUserRound, CircleX, ClipboardCheck, Copy,
  ClipboardList, Clock, CloudUpload, Download, Ellipsis, ExternalLink, Eye, EyeOff, FileCheck, FileSpreadsheet,
  FileText, FolderOpen, GraduationCap, Handshake, Headset, Inbox, Info, LayoutDashboard, Lock, LogIn, LogOut,
  Mail, MapPin, Menu, MessageSquareText, NotebookPen, PanelLeftClose, PanelLeftOpen, Pencil, Plus, RefreshCw,
  Search, Settings, ShieldCheck, SquarePen, Star, Trash2, TriangleAlert, Undo2, UserCheck, UserRound, Users,
  UsersRound, X, Sparkles, Target, Layers, School, ListChecks, Paperclip, KeyRound, Hourglass, Flag, Send, Save,
  IdCard, Phone, Filter, UserPlus, Link2, FileUp, TrendingUp,
} from 'lucide-react'

// Bảng ánh xạ: tên ngữ nghĩa (và tên icon Bootstrap cũ) → icon Lucide.
const icons = {
  'x-lg': X, x: X, close: X, 'plus-lg': Plus, plus: Plus, search: Search, 'chevron-right': ChevronRight,
  'chevron-left': ChevronLeft, 'chevron-down': ChevronDown, 'chevrons-left': ChevronsLeft, 'chevrons-right': ChevronsRight,
  person: UserRound, user: UserRound, 'person-circle': CircleUserRound, people: Users, users: UsersRound,
  'arrow-clockwise': RefreshCw, refresh: RefreshCw, lock: Lock, eye: Eye, 'eye-slash': EyeOff, 'check-lg': Check, check: Check,
  calendar3: CalendarDays, calendar: CalendarDays, 'calendar-event': CalendarClock, 'calendar-x': CalendarX,
  'calendar-check': CalendarCheck, buildings: Building2, building: Building2, 'building-check': Building2,
  'arrow-right': ArrowRight, 'arrow-left': ArrowLeft, 'arrow-up': ArrowUp, 'arrow-up-right': ArrowUpRight, 'exclamation-circle': CircleAlert,
  'exclamation-triangle': TriangleAlert, 'file-earmark-text': FileText, 'file-text': FileText, 'file-earmark-check': FileCheck,
  'file-earmark-excel': FileSpreadsheet, 'file-earmark-pdf': FileText, 'file-up': FileUp, bell: Bell, list: Menu, menu: Menu,
  'box-arrow-right': LogOut, 'box-arrow-in-right': LogIn, mortarboard: GraduationCap, 'mortarboard-fill': GraduationCap,
  'info-circle': Info, download: Download, upload: CloudUpload, 'cloud-arrow-up': CloudUpload, 'x-circle': CircleX,
  'check-circle': CircleCheck, 'clipboard-check': ClipboardCheck, clipboard: ClipboardList, inbox: Inbox,
  envelope: Mail, mail: Mail, 'map-pin': MapPin, briefcase: Briefcase, pencil: Pencil, 'pencil-square': SquarePen, trash: Trash2, trash3: Trash2,
  clock: Clock, 'shield-check': ShieldCheck, 'arrow-return-left': Undo2, 'bar-chart': ChartColumn, 'bar-chart-line': ChartLine,
  'pie-chart': ChartPie, 'person-video3': GraduationCap, 'person-check': UserCheck, 'person-lines-fill': Handshake,
  gear: Settings, 'chat-left-text': MessageSquareText, messages: MessageSquareText, award: Award, star: Star,
  headset: Headset, book: BookOpen, notebook: NotebookPen, 'folder2-open': FolderOpen, folder: FolderOpen, grid: LayoutDashboard,
  'grid-1x2': LayoutDashboard, 'graph-up': TrendingUp, trending: TrendingUp, location: MapPin, 'geo-alt': MapPin,
  circle: Circle, more: Ellipsis, external: ExternalLink, sparkles: Sparkles, target: Target, layers: Layers, school: School,
  checklist: ListChecks, paperclip: Paperclip, key: KeyRound, hourglass: Hourglass, flag: Flag, send: Send, save: Save,
  'id-card': IdCard, phone: Phone, filter: Filter, 'user-plus': UserPlus, copy: Copy, link: Link2, 'panel-close': PanelLeftClose,
  'panel-open': PanelLeftOpen, handshake: Handshake, 'user-round': UserRound, files: FileText, 'chart-pie': ChartPie, 'file-earmark': FileText, 'journal-text': NotebookPen, 'person-vcard': IdCard, 'building-fill': Building2, 'people-fill': Users, }

export default function Icon({ name, size = 18, strokeWidth = 1.9, className = '', ...rest }) {
  const Glyph = icons[name] || Circle
  const decorative = !rest['aria-label'] && !rest.title
  return <Glyph size={size} strokeWidth={strokeWidth} className={`ic ${className}`.trim()} aria-hidden={decorative ? 'true' : undefined} focusable="false" {...rest} />
}
