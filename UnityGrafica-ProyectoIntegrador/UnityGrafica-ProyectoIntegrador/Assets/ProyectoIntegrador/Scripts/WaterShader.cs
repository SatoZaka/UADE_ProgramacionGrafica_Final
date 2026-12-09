using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class WaterShader : MonoBehaviour
{
    [SerializeField] private Material waterMaterial;
    [SerializeField] private Transform boatTail;
    // Start is called before the first frame update
    void Start()
    {
        
    }

    // Update is called once per frame
    void Update()
    {
        Vector3 position = boatTail.position;

        waterMaterial.SetVector("_TailPosition", position);
    }
}
