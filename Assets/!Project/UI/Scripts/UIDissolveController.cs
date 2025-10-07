using UnityEngine;
using UnityEngine.UI;

[RequireComponent(typeof(Graphic))]
public class UIDissolveController : MonoBehaviour
{
    [Range(0f, 1f)]
    [SerializeField] private float _dissolveAmount = 0f;

    private Material _runtimeMaterial;
    private Graphic _graphic;
    private float _prevDissolve = -1f;

    void Awake()
    {
        _graphic = GetComponent<Graphic>();

        // Создаем копию материала, чтобы не менять общий экземпляр
        _runtimeMaterial = Instantiate(_graphic.material);
        _graphic.material = _runtimeMaterial;
    }

    void Update()
    {
        if (Mathf.Abs(_prevDissolve - _dissolveAmount) > Mathf.Epsilon)
        {
            _runtimeMaterial.SetFloat("_DissolveAmount", _dissolveAmount);
            _prevDissolve = _dissolveAmount;
        }
    }
}
