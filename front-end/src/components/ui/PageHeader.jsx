export default function PageHeader({ title, actions, children }) {
  return <header className="ui-page-header"><div><h1>{title}</h1></div>{(actions || children) && <div className="ui-page-actions">{actions || children}</div>}</header>
}
