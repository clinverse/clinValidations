library(S7)

clindata <- S7::new_class(
  "clindata",
  properties = list(
    data_path = S7::new_property(
      S7::class_character,
      validator = function(value) {
        if (!fs::file_exists(value)) {
          "Must be valid path"
        }
        file_ext <- fs::path_ext(value)
        switch (file_ext,
          "sas7bdat" = {
            return(NULL)
          },
          "xpt" = {
            return(NULL)
          }, {
            glue::glue(
              "{file_ext} files not supported"
            )
          }
        )
      }
    ),
    data_ext = S7::new_property(
      S7::class_character,
      getter = function(self) {
        fs::path_ext(self@data_path)
      }
    ),
    name = S7::new_property(
      S7::class_character,
      getter = function(self) {
        basename(self@data_path)
      }
    ),
    dataset_type = S7::new_property(
      S7::class_character,
      validator = function(value) {
        switch(
          value,
          "raw" = {
            return(NULL)
          },
          "sdtm" = {
            return(NULL)
          },
          "adam" = {
            return(NULL)
          },
          glue::glue(
            "{value} type dataset not supported"
          )
        )
      }
    ),
    data = S7::new_property(
      S7::class_data.frame,
      getter = function(self) {
        switch (self@data_ext,
          "sas7bdat" = {
            haven::read_sas(self@data_path)
          },
          "xpt" = {
            haven::read_xpt(self@data_path)
          },
          "parquet" = {
            arrow::read_parquet(self@data_path)
          },
          {
            glue::glue(
              "{self@data_ext} files are not supported"
            )
          }
        )
      }
    ),
    col_labels = S7::new_property(
      class = S7::class_vector,
      getter = function(self) {
        labels <- lapply(
          self@data,
          function(col) attr(col, "label")
        )
        names(labels) <- colnames(self@data)
        labels
      }
    ),
    metadata = S7::new_property(
      class = S7::class_list,
      getter = function(self) {
        as.list(
          fs::file_info(self@data_path)
        )
      }
    )
  )
)

data_sas <- clindata(
  data_path = "sample_data/eventrepository.sas7bdat",
  "raw"
)
data_sas@col_labels
