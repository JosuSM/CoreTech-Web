export default function FilterBar({ filters, onChange, onReset }) {
  return (
    <div className="filter-bar">
      {filters.map((filter) => {
        if (filter.type === 'select') {
          return (
            <div key={filter.key} className="filter-item">
              <label className="filter-label">{filter.label}</label>
              <select
                className="filter-control"
                value={filter.value}
                onChange={(e) => onChange(filter.key, e.target.value)}
              >
                <option value="">Todos</option>
                {filter.options.map((opt) => (
                  <option key={opt.value} value={opt.value}>
                    {opt.label}
                  </option>
                ))}
              </select>
            </div>
          );
        }

        if (filter.type === 'text') {
          return (
            <div key={filter.key} className="filter-item">
              <label className="filter-label">{filter.label}</label>
              <input
                className="filter-control"
                type="text"
                placeholder={filter.placeholder || ''}
                value={filter.value}
                onChange={(e) => onChange(filter.key, e.target.value)}
              />
            </div>
          );
        }

        if (filter.type === 'number') {
          return (
            <div key={filter.key} className="filter-item">
              <label className="filter-label">{filter.label}</label>
              <input
                className="filter-control"
                type="number"
                placeholder={filter.placeholder || ''}
                value={filter.value}
                onChange={(e) => onChange(filter.key, e.target.value)}
                min={filter.min}
                step={filter.step}
              />
            </div>
          );
        }

        return null;
      })}

      {onReset && (
        <div className="filter-item filter-item--reset">
          <button className="filter-reset" onClick={onReset}>
            Limpar
          </button>
        </div>
      )}
    </div>
  );
}
