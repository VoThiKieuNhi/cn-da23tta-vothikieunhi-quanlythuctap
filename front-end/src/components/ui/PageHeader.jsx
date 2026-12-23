export default function PageHeader({ title, subtitle, actions, children }) {
  return <header className="ui-page-header"><div><h1>{title}</h1>{subtitle && <p>{subtitle}</p>}</div>{(actions || children) && <div className="ui-page-actions">{actions || children}</div>}</header>
}
